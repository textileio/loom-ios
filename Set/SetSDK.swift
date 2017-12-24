import UIKit
import JavaScriptCore

public class SetSDK {

  internal enum State {
    case stopped
    case launching
    case running
  }

  internal static let triggerMinInterval: TimeInterval = 1.0
  internal static let touchInterval: TimeInterval = 3600.0
  internal static let internalEvents: [String] = ["sdk-launch", "app-active", "app-inactive"]

  public static let instance: SetSDK = SetSDK()

  internal lazy var version: String = {
    for bundle in Bundle.allBundles {
      if let v = bundle.object(forInfoDictionaryKey: "version") as? String {
        return v
      }
    }
    return "unknown"
  }()

  internal var configuration: Configuration!
  internal var apiClient: SetAPIClient!
  internal var userInfo: UserInfo!

  internal var runtime: JSValue?

  internal var gpsVisits: GPSVisits!
  internal var gpsRouteManager: GPSRouteManager!

  internal var storage: Storage?
  internal var contextEventQueue: PersistentQueue<ContextEvent>?
  internal var streamPersister: StreamPersister?

  internal let deviceToken: Variable<String?> = Variable(nil)
  internal let userName: Variable<String?> = Variable(nil)

  internal var disposeBag = DisposeBag()

  internal let notifier = Notifier()

  internal lazy var tickGenerator: TickGenerator = ProductionTickGenerator(instance: self)
  internal let tickQueue = PersistentQueue<StreamData>(name: "ticks")

  internal let permissionsManager = PermissionsManager()

  internal var state = State.stopped
  internal var lastTrigger = Date.distantPast

  // Dashboard helpers
  internal let updateDash: Variable<Void> = Variable(())

  internal var context: JSContext?

  internal var syncToServer: Bool {
    return configuration?.countryCode == "US" && tickGenerator is ProductionTickGenerator
  }

  fileprivate init() {}

  /**
   Start the SetSDK

   - parameter configuration: a Configuration settings object
   - parameter completion: startup callback

   Example:

       SetSDK.launch(configuration: configuration, completion: completionHandler)
   */
  public func launch(with configuration: Configuration, completion: @escaping (SetError?) -> Void) {
    guard state == .stopped else {
      completion(.sdkAlreadyRunning)
      return
    }
    self.configuration = configuration
    self.apiClient = SetAPIClient(configuration: configuration)

    state = .launching

    do {
      storage = try Storage(scope: configuration.storageScope)
    } catch {
      completion(.internalError)
      state = .stopped
      return
    }

    if configuration.resetPersistence {
      deleteStorageData()
    }

    TokenData.initialize(storage: storage)

    if syncToServer {
      contextEventQueue = PersistentQueue<ContextEvent>(scope: configuration.storageScope, name: "contextEvents")
      streamPersister = StreamPersister(queue: PersistentQueue<StreamData>(scope: configuration.storageScope, name: "streamData"))
    }

    if self.configuration.resetPersistence {
      self.deleteQueueData()
    }

    let clientToken = TokenData.instance.tokenForScope(.client)
    let clientRegistration: Observable<Token>
    if clientToken?.isValidForSubjectId(configuration.clientId) == true {
      clientRegistration = Observable.just(clientToken!)
    } else {
      clientRegistration = apiClient.registerClient()
    }

    let userToken = TokenData.instance.tokenForScope(.user)
    let userRegistration: Observable<Token>
    if userToken?.isValidForSubjectId(configuration.userId) == true {
      userRegistration = Observable.just(userToken!)
    } else {
      userRegistration = apiClient.registerUser()
    }

    let serverRegistration = clientRegistration
      .flatMap { _ in
        return userRegistration
      }
      .map { _ in () }

    return serverRegistration
      .subscribe(onNext: { [weak self] _ in
        self?.buildJSComponents()
        self?.buildSwiftComponents()
        if self?.tickGenerator is ProductionTickGenerator {
          self?.setupRealtimeListeners()
        }
        DispatchQueue.main.async {
          self?.state = .running
          completion(nil)
          self?.trigger(tickType: .customEvent(name: "sdk-launch", date: now))
        }
      }, onError: { [weak self] error in
        if case NetworkError.statusCode(let response, _) = error,
           response.statusCode == 401 || response.statusCode == 403 || response.statusCode == 404 {
          completion(.invalidAppToken)
        } else {
          completion(.internalError)
        }
        self?.state = .stopped
      })
      .addDisposableTo(disposeBag)
  }

  /**
   Shutdown the SetSDK

   Example:

       SetSDK.shutDown()
   */
  // TODO: Exactly which components need to be nil'd here?
  public func shutDown() {
    gpsVisits.stop()
    gpsRouteManager.stop()
    contextEventQueue = nil
    streamPersister = nil
    configuration = nil
    apiClient = nil
    userInfo = nil
    runtime = nil
    disposeBag = DisposeBag()
    state = .stopped
  }

  internal func registeredForPushNotifications(withToken token: String) {
    deviceToken.value = token
  }

  internal func trigger(tickType type: TickType, completion: @escaping () -> Void = {}) {
    // Generate a tick
    self.tickGenerator.generate(type: type) { tick in
      guard let tick = tick else {
        completion()
        return
      }
      // Persist the tick for syncing to server
      if self.tickGenerator is ProductionTickGenerator {
        self.streamPersister?.write(tick)
      }
      // Queue up the tick for SDK processing
      let streamDataTick = StreamData(
        id: tick.streamId,
        type: tick.streamType.rawValue,
        timestamp: tick.streamTimestamp,
        sdkVersion: SetSDK.instance.version,
        data: tick.encodeStreamData()
      )
      self.tickQueue.enqueue(item: streamDataTick)
      if self.state == .running {
        self.processTicks(completion: completion)
      }
    }
  }

  internal func processTicks(completion: @escaping () -> Void = {}) {

    let (ticks, complete) = tickQueue.dequeueAll()

    ticks
      .map { $0.toJSON() }
      .forEach { _ = runtime?.invokeMethod("updateWith", withArguments: [$0]) }

    complete(.clear)

    // Notify Dashboard of update
    updateDash.value = ()

    // Save
    self.saveComponents()

    // Throttle downstream tick handling after sketch + location state updates
    guard now.timeIntervalSince(self.lastTrigger) > SetSDK.triggerMinInterval else {
      completion()
      return
    }
    self.lastTrigger = now

    // Send any pending context events to server
    self.uploadContextEvents {
      self.uploadStreamData(completion: completion)
    }
  }

  private func buildJSComponents() {
    context = loadLoom()
    let persistedData: Data? = self.storage?.retrieveObject(forKey: Storage.Keys.loomState)
    let args: [Any] = persistedData != nil ? [String(data: persistedData!, encoding: .utf8) as Any] : []
    runtime = context?.objectForKeyedSubscript("global")
      .objectForKeyedSubscript("runtime")
      .invokeMethod("start", withArguments: args)
  }

  private func buildSwiftComponents() {

    // Load last user info
    if let persistedUserInfo: UserInfo = storage?.retrieveObject(forKey: Storage.Keys.userInfo) {
      userInfo = persistedUserInfo
    } else {
      userInfo = UserInfo()
      try? storage?.store(object: userInfo, withKey: Storage.Keys.userInfo)
    }

    // Load gps visits
    gpsVisits = GPSVisits(trigger: trigger)

    // Load gps route manager
    gpsRouteManager = GPSRouteManager(trigger: trigger)
  }

  private func saveComponents() {

  }

  private func setupRealtimeListeners() {

    // Send device token changes to the server
    deviceToken.asObservable()
      .subscribe(onNext: { [weak self] token in
        guard let `self` = self, let token = token else {
          return
        }
        self.update(deviceToken: token)
      })
      .disposed(by: disposeBag)

    // Send user name changes to the server
    userName.asObservable()
      .subscribe(onNext: { [weak self] userName in
        guard let `self` = self, let userName = userName else {
          return
        }
        self.update(userName: userName)
      })
      .disposed(by: disposeBag)

    // Add application state listeners
    NotificationCenter.default.addObserver(self,
                                           selector:#selector(applicationDidBecomeActive(_:)),
                                           name:NSNotification.Name.UIApplicationDidBecomeActive,
                                           object: nil)
    NotificationCenter.default.addObserver(self,
                                           selector:#selector(applicationDidEnterBackground(_:)),
                                           name:NSNotification.Name.UIApplicationDidEnterBackground,
                                           object: nil)

    // Start the GPS visits provider
    gpsVisits.start()
  }

  private func deleteStorageData() {
    try? storage?.deleteObject(withKey: TokenScope.client)
    try? storage?.deleteObject(withKey: TokenScope.user)
    try? storage?.deleteObject(withKey: TokenScope.none)
    try? storage?.deleteObject(withKey: Storage.Keys.userInfo)
    try? storage?.deleteObject(withKey: Storage.Keys.clusters)
    try? storage?.deleteObject(withKey: Storage.Keys.wifiRecords)
    try? storage?.deleteObject(withKey: Storage.Keys.wifiLocations)
    try? storage?.deleteObject(withKey: Storage.Keys.gpsLocationState)
    try? storage?.deleteObject(withKey: Storage.Keys.wifiLocationState)
    try? storage?.deleteObject(withKey: Storage.Keys.labels)
    try? storage?.deleteObject(withKey: Storage.Keys.transitions)
    try? storage?.deleteObject(withKey: Storage.Keys.occurrencesHistograms)
    try? storage?.deleteObject(withKey: Storage.Keys.weekDayHistograms)
    try? storage?.deleteObject(withKey: Storage.Keys.checkInHistograms)
    try? storage?.deleteObject(withKey: Storage.Keys.checkOutHistograms)
    try? storage?.deleteObject(withKey: Storage.Keys.durationsHistograms)
    try? storage?.deleteObject(withKey: Storage.Keys.dwellTimesHistograms)
    try? storage?.deleteObject(withKey: Storage.Keys.customEventsHistograms)
    try? storage?.deleteObject(withKey: Storage.Keys.homeCycles)
    try? storage?.deleteObject(withKey: Storage.Keys.workCycles)
    try? storage?.deleteObject(withKey: Storage.Keys.contextStateCollection)
    try? storage?.deleteObject(withKey: Storage.Keys.eventContextData)
    try? storage?.deleteObject(withKey: Storage.Keys.contextHandlers)
    try? storage?.deleteObject(withKey: Storage.Keys.durationNeuralNetLayerData)
    try? storage?.deleteObject(withKey: Storage.Keys.durationNeuralNetOptimizerData)
    try? storage?.deleteObject(withKey: Storage.Keys.durationNeuralNetInterpreterLogs)
    permissionsManager.disableMotionActivity()
  }

  private func deleteQueueData() {
    contextEventQueue?.clear()
    streamPersister?.queue.clear()
  }

  @objc private func applicationDidBecomeActive(_ notification: NSNotification) {
    trigger(tickType: .customEvent(name: "app-active", date: now))
  }

  @objc private func applicationDidEnterBackground(_ notification: NSNotification) {
    trigger(tickType: .customEvent(name: "app-inactive", date: now))
  }
}
