import UIKit
import JavaScriptCore

public class SetSDK {

  internal enum State {
    case stopped
    case launching
    case running
  }

  internal enum AuthorizationState {
    case unauthorized
    case authorizing
    case authorized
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

  internal lazy var gpsVisits: GPSVisits = GPSVisits(trigger: self.trigger)
  internal lazy var gpsRouteManager: GPSRouteManager = GPSRouteManager(trigger: self.trigger)

  internal var storage: Storage?
  internal var streamPersister: StreamPersister?

  internal var deviceToken: String? {
    didSet {
      guard let token = deviceToken else {
        return
      }
      update(deviceToken: token)
    }
  }

  internal var userName: String? {
    didSet {
      guard let userName = userName else {
        return
      }
      update(userName: userName)
    }
  }

  internal let notifier = Notifier()

  internal lazy var tickGenerator: TickGenerator = ProductionTickGenerator(instance: self)
  internal let tickQueue = PersistentQueue<StreamData>(name: "ticks")

  internal let permissionsManager = PermissionsManager()

  internal var state = State.stopped
  internal var authorizationState = AuthorizationState.unauthorized

  internal var lastTrigger = Date.distantPast

  internal var context: JSContext?

  internal var syncToServer: Bool {
    return configuration?.countryCode == "US" && tickGenerator is ProductionTickGenerator
  }

  fileprivate init() {
    // Trigger these lazy vars to load
    let _ = gpsVisits
    let _ = gpsRouteManager
  }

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
      streamPersister = StreamPersister(queue: PersistentQueue<StreamData>(scope: configuration.storageScope, name: "streamData"))
    }

    if self.configuration.resetPersistence {
      self.deleteQueueData()
    }

    let clientToken = TokenData.instance.tokenForScope(.client)
    let clientRegistration: (@escaping (Token?, HTTPURLResponse?, Error?) -> Void) -> Void
    if clientToken?.isValidForSubjectId(configuration.clientId) == true {
      clientRegistration = { completion in
        completion(clientToken!, nil, nil)
      }
    } else {
      clientRegistration = apiClient.registerClient
    }

    let userToken = TokenData.instance.tokenForScope(.user)
    let userRegistration: (@escaping (Token?, HTTPURLResponse?, Error?) -> Void) -> Void
    if userToken?.isValidForSubjectId(configuration.userId) == true {
      userRegistration = { completion in
        completion(userToken!, nil, nil)
      }
    } else {
      userRegistration = apiClient.registerUser
    }

    clientRegistration { _, response, error in
      DispatchQueue.main.async {
        if let error = error {
          completion(.error(error: error))
          self.state = .stopped
          return
        }
        if let response = response, !response.successfulResponseCode {
          completion(.invalidAppToken)
          self.state = .stopped
          return
        }
        userRegistration { _, response, error in
          DispatchQueue.main.async {
            if let error = error {
              completion(.error(error: error))
              self.state = .stopped
              return
            }
            if let response = response, !response.successfulResponseCode {
              completion(.invalidAppToken)
              self.state = .stopped
              return
            }
            self.buildJSComponents()
            self.buildSwiftComponents()
            if self.tickGenerator is ProductionTickGenerator {
              self.setupRealtimeListeners()
            }
            self.state = .running
            completion(nil)
            self.trigger(tickType: .customEvent(name: "sdk-launch", date: now))
          }
        }
      }
    }
  }

  /**
   Shutdown the SetSDK

   Example:

       SetSDK.shutDown()
   */
  // TODO: Exactly which components need to be nil'd here?
  public func shutDown() {
    streamPersister = nil
    configuration = nil
    apiClient = nil
    userInfo = nil
    runtime = nil
    state = .stopped
  }

  internal func registeredForPushNotifications(withToken token: String) {
    deviceToken = token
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

    // Save
    self.saveComponents()

    // Throttle downstream tick handling after sketch + location state updates
    guard now.timeIntervalSince(self.lastTrigger) > SetSDK.triggerMinInterval else {
      completion()
      return
    }
    self.lastTrigger = now

    // Send any pending stream data to server
    self.uploadStreamData(completion: completion)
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
  }

  private func saveComponents() {

  }

  private func setupRealtimeListeners() {
    // Add application state listeners
    NotificationCenter.default.addObserver(self,
                                           selector:#selector(applicationDidBecomeActive(_:)),
                                           name:NSNotification.Name.UIApplicationDidBecomeActive,
                                           object: nil)
    NotificationCenter.default.addObserver(self,
                                           selector:#selector(applicationDidEnterBackground(_:)),
                                           name:NSNotification.Name.UIApplicationDidEnterBackground,
                                           object: nil)
  }

  private func deleteStorageData() {
    try? storage?.deleteObject(withKey: TokenScope.client)
    try? storage?.deleteObject(withKey: TokenScope.user)
    try? storage?.deleteObject(withKey: TokenScope.none)
    try? storage?.deleteObject(withKey: Storage.Keys.userInfo)
    permissionsManager.disableMotionActivity()
  }

  private func deleteQueueData() {
    streamPersister?.queue.clear()
  }

  @objc private func applicationDidBecomeActive(_ notification: NSNotification) {
    trigger(tickType: .customEvent(name: "app-active", date: now))
  }

  @objc private func applicationDidEnterBackground(_ notification: NSNotification) {
    trigger(tickType: .customEvent(name: "app-inactive", date: now))
  }
}
