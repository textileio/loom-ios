import UIKit
import JavaScriptCore

public class Loom {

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

  public static var featureSetCallback: (([String : Any]) -> Void)?

  internal static let triggerMinInterval: TimeInterval = 1.0
  internal static let touchInterval: TimeInterval = 3600.0
  internal static let internalEvents: [String] = ["sdk-launch", "app-active", "app-inactive"]

  internal static let instance: Loom = Loom(configuration: Configuration())

  internal lazy var loomIOSVersion: String = {
    let bundle = Bundle(identifier: "io.textile.loom")
      ?? Bundle(identifier: "com.set.app")
      ?? Bundle(identifier: "com.set.app-staging")
      ?? Bundle(identifier: "com.set.app-development")
      ?? Bundle(for: Loom.self)
    return (bundle.object(forInfoDictionaryKey: "LoomIOSVersion") as? String) ?? "unknown"
  }()

  internal var configuration: Configuration {
    didSet {
      processConfiguration()
    }
  }
  internal var credentials: Credentials?
  internal var apiClient: LoomAPIClient?
  internal lazy private(set) var loggly: Loggly = {
    let loggly = Loggly()
    let loomIOSVersionTag = "loom-ios-version_\(Loom.instance.loomIOSVersion)"
    let loomCoreVersionTag = "loom-core-version_\(Loom.instance.loomCoreVersion)"
    loggly.tags = [loomIOSVersionTag, loomCoreVersionTag]
    return loggly
  }()

  internal lazy var gpsVisits: GPSVisits = GPSVisits(trigger: self.trigger)
  internal lazy var gpsRouteManager: GPSRouteManager = GPSRouteManager(trigger: self.trigger)
  internal var storage = Storage()
  internal var streamPersister: StreamPersister?
  internal var featureSetsQueue: PersistentQueue<Data>?
  internal var jsContextErrorsQueue: PersistentQueue<Data>?
  internal let tickQueue = PersistentQueue<StreamData>(name: "ticks")
  internal var userInfo = UserInfo()
  internal let notifier = Notifier()

  internal var jsContext: JSContext?
  internal var jsLoom: JSManagedValue?
  internal var jsRuntime: JSManagedValue?

  internal var state = State.stopped
  internal var authorizationState = AuthorizationState.unauthorized
  internal var lastTrigger = Date.distantPast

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

  internal init(configuration: Configuration) {
    self.configuration = configuration
    state = .launching
    UIApplication.shared.registerForRemoteNotifications()
    processConfiguration()
    // Trigger these lazy vars to load
    _ = gpsVisits
    _ = gpsRouteManager
    state = .running
  }

  internal func authorize(with credentials: Credentials, completion: @escaping (LoomError?) -> Void) {
    guard authorizationState == .unauthorized else {
      completion(.authorizationAlreadyInProcess)
      return
    }
    self.credentials = credentials
    self.apiClient = LoomAPIClient(configuration: configuration, credentials: credentials)

    authorizationState = .authorizing

    let clientToken = TokenData.instance.tokenForScope(.client)
    let clientRegistration: ((@escaping (Token?, HTTPURLResponse?, Error?) -> Void) -> Void)?
    if clientToken?.isValidForSubjectId(credentials.clientId) == true {
      clientRegistration = { completion in
        completion(clientToken!, nil, nil)
      }
    } else {
      clientRegistration = apiClient?.registerClient
    }

    let userToken = TokenData.instance.tokenForScope(.user)
    let userRegistration: ((@escaping (Token?, HTTPURLResponse?, Error?) -> Void) -> Void)?
    if userToken?.isValidForSubjectId(configuration.userId) == true {
      userRegistration = { completion in
        completion(userToken!, nil, nil)
      }
    } else {
      userRegistration = apiClient?.registerUser
    }

    clientRegistration? { _, response, error in
      DispatchQueue.main.async {
        if let error = error {
          completion(.error(error: error))
          self.authorizationState = .unauthorized
          return
        }
        if let response = response, !response.successfulResponseCode {
          completion(.invalidAppToken)
          self.authorizationState = .unauthorized
          return
        }
        userRegistration? { _, response, error in
          DispatchQueue.main.async {
            if let error = error {
              completion(.error(error: error))
              self.authorizationState = .unauthorized
              return
            }
            if let response = response, !response.successfulResponseCode {
              completion(.invalidAppToken)
              self.authorizationState = .unauthorized
              return
            }
            self.authorizationState = .authorized
            completion(nil)
            self.trigger(tickType: .customEvent(name: "sdk-launch", date: now))
          }
        }
      }
    }
  }

  internal func registeredForPushNotifications(withToken token: String) {
    deviceToken = token
  }

  internal func trigger(tickType type: TickType, completion: @escaping () -> Void = {}) {
    // Generate a tick
    self.configuration.tickGenerator.generate(type: type) { tick in
      guard let tick = tick else {
        completion()
        return
      }
      // Persist the tick for syncing to server
      if self.configuration.tickGenerator is ProductionTickGenerator {
        self.streamPersister?.write(tick)
      }
      // Queue up the tick for SDK processing
      let streamDataTick = StreamData(
        id: tick.streamId,
        type: tick.streamType.rawValue,
        timestamp: tick.streamTimestamp,
        sdkVersion: Loom.instance.loomIOSVersion,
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
      .forEach {
        _ = jsLoom?.value.invokeMethod("updateWith", withArguments: [$0])
      }

    complete(.clear)

    // Throttle downstream tick handling after sketch + location state updates
    guard now.timeIntervalSince(self.lastTrigger) > Loom.triggerMinInterval else {
      completion()
      return
    }
    self.lastTrigger = now

    // Send any pending stream data and feature sets to server
    self.uploadStreamData {
      self.uploadFeatureSets {
        self.uploadJsContextErrors(completion: completion)
      }
    }
  }

  private func buildJSComponents() {
    jsContext = loadLoom()
    let persistedData: Data? = self.storage.retrieveObject(forKey: Storage.Keys.loomState)
    let stateString = persistedData != nil ? String(data: persistedData!, encoding: .utf8) : "{}"
    let args = [stateString as Any]
    let jsRuntime = jsContext?.objectForKeyedSubscript("global").objectForKeyedSubscript("runtime")
    let jsLoom = jsRuntime?.invokeMethod("start", withArguments: args)
    self.jsRuntime = JSManagedValue(value: jsRuntime)
    self.jsLoom = JSManagedValue(value: jsLoom)
    NotificationCenter.default.post(name: .jsStateAvailable, object: stateString)
  }

  private func buildSwiftComponents() {

  }

  private func processConfiguration() {
    NotificationCenter.default.removeObserver(self, name: NSNotification.Name.UIApplicationDidBecomeActive, object: nil)
    NotificationCenter.default.removeObserver(self, name: NSNotification.Name.UIApplicationDidEnterBackground, object: nil)

    if let credentials = credentials {
      apiClient = LoomAPIClient(configuration: configuration, credentials: credentials)
    }

    storage = Storage(scope: configuration.storageScope)
    TokenData.initialize(storage: storage)

    // Load last user info
    if let persistedUserInfo: UserInfo = storage.retrieveObject(forKey: Storage.Keys.userInfo) {
      userInfo = persistedUserInfo
    } else {
      userInfo = UserInfo()
      storage.store(object: userInfo, withKey: Storage.Keys.userInfo)
    }

    if configuration.tickGenerator is ProductionTickGenerator {
      setupRealtimeListeners()
    }

    if configuration.syncToServer {
      streamPersister = StreamPersister(queue: PersistentQueue<StreamData>(scope: configuration.storageScope, name: "streamData"))
      featureSetsQueue = PersistentQueue<Data>(name: "featureSets")
      jsContextErrorsQueue = PersistentQueue<Data>(name: "jsContextErrors")
    } else {
      streamPersister = nil
      featureSetsQueue = nil
      jsContextErrorsQueue = nil
    }
    if configuration.resetPersistence {
      deleteStorageData()
      deleteQueueData()
    }
    buildJSComponents()
    buildSwiftComponents()
  }

  private func setupRealtimeListeners() {
    // Add application state listeners
    NotificationCenter.default.addObserver(self,
                                           selector: #selector(applicationDidBecomeActive(_:)),
                                           name: .UIApplicationDidBecomeActive,
                                           object: nil)
    NotificationCenter.default.addObserver(self,
                                           selector: #selector(applicationDidEnterBackground(_:)),
                                           name: .UIApplicationDidEnterBackground,
                                           object: nil)
  }

  private func deleteStorageData() {
    storage.deleteObject(withKey: TokenScope.client)
    storage.deleteObject(withKey: TokenScope.user)
    storage.deleteObject(withKey: TokenScope.none)
    storage.deleteObject(withKey: Storage.Keys.userInfo)
    storage.deleteObject(withKey: Storage.Keys.loomState)
  }

  private func deleteQueueData() {
    tickQueue.clear()
    streamPersister?.queue.clear()
    featureSetsQueue?.clear()
  }

  @objc private func applicationDidBecomeActive(_ notification: NSNotification) {
    trigger(tickType: .customEvent(name: "app-active", date: now))
  }

  @objc private func applicationDidEnterBackground(_ notification: NSNotification) {
    trigger(tickType: .customEvent(name: "app-inactive", date: now))
  }
}
