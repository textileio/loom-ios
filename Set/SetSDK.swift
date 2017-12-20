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

  internal var applicationStateProvider: ApplicationStateProvider!
  internal var batteryStateProvider: BatteryStateProvider!
  internal var wifiRecordsProvider: WifiRecordsProvider!
  internal var activityRecordsProvider: ActivityRecordsProvider!

  internal var runtime: JSValue!

  internal var gpsVisits: GPSVisits!
  internal var gpsRouteManager: GPSRouteManager!
  internal var wifiVisits: WifiVisits!

  internal var gpsLocationState: GPSLocationState!
  internal var wifiLocationState: WifiLocationState!

  internal var clustersSketch: Clusters!
  internal var wifiLocations: WifiLocations!
  internal var labelsSketch: Labels!
  internal var checkInSketch: Occurrences!
  internal var checkOutSketch: Occurrences!
  internal var weekDaySketch: Occurrences!
  internal var dwellTimesSketch: Durations!
  internal var occurrencesSketch: Occurrences!
  internal var homeCyclesSketch: Cycles!
  internal var workCyclesSketch: Cycles!
  internal var transitionsSketch: Transitions!
  internal var durationsSketch: Durations!
  internal var customEventsSketch: CustomEvents!
  internal var chargingSketch: TemporalHistograms!

  internal var featureManager: FeatureManager!
  internal var contextManager: ContextManager!

  internal var storage: Storage?
  internal var contextEventQueue: PersistentQueue<ContextEvent>?
  internal var syncer: Syncer?
  internal var streamPersister: StreamPersister?

  internal let deviceToken: Variable<String?> = Variable(nil)
  internal let userName: Variable<String?> = Variable(nil)

  internal var disposeBag = DisposeBag()

  internal let notifier = Notifier()

  internal let permissionsManager: PermissionsManager = PermissionsManager()

  internal var state = State.stopped
  internal var lastTrigger = Date.distantPast

  // Dashboard helpers
  internal let updateDash: Variable<Void> = Variable(())

  internal var context: JSContext?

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

    let createQueues: Observable<Void>
    if configuration.syncToServer {
      let createContextEventsQueue = queueCreationObservable(forType: ContextEvent.self, andName: "contextEvents")
        .do(onNext: { [unowned self] queue in
          self.contextEventQueue = queue
        })
        .map { _ in () }
      let createSyncActionsQueue = queueCreationObservable(forType: SyncAction.self, andName: "syncActions")
        .do(onNext: { queue in
          self.syncer = Syncer(queue: queue)
        })
        .map { _ in () }
      let createStreamDataQueue = queueCreationObservable(forType: StreamData.self, andName: "streamData")
        .do(onNext: { queue in
          self.streamPersister = StreamPersister(queue: queue)
        })
        .map { _ in () }

      createQueues = Observable.combineLatest(
        createContextEventsQueue,
        createSyncActionsQueue,
        createStreamDataQueue
      ) { _, _, _ in
        return ()
      }
    } else {
      createQueues = Observable.just(())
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

    createQueues
      .do(onNext: { [unowned self] _ in
        if self.configuration.resetPersistence {
          self.deleteQueueData()
        }
      })
      .flatMap { _ in
        return serverRegistration
      }
      .subscribe(onNext: { [weak self] _ in
        self?.buildJSComponents {
          self?.buildSwiftComponents()
          if self?.configuration.tickGenerator is ProductionTickGenerator {
            self?.setupRealtimeListeners()
          }
          DispatchQueue.main.async {
            self?.state = .running
            completion(nil)
            self?.trigger(tickType: .customEvent(name: "sdk-launch", date: now))
          }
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
    syncer = nil
    streamPersister = nil
    configuration = nil
    apiClient = nil
    userInfo = nil
    featureManager = nil
    contextManager = nil
    runtime = nil
    disposeBag = DisposeBag()
    state = .stopped
  }

  internal func registeredForPushNotifications(withToken token: String) {
    deviceToken.value = token
  }

  internal func trigger(tickType type: TickType, completion: @escaping () -> Void = {}) {

    // Generate a tick
    configuration.tickGenerator.generate(type: type) { tick in
      guard let tick = tick else {
        completion()
        return
      }
      self.handle(tick: tick, completion: completion)
    }
  }

  internal func handle(tick: Tick, completion: @escaping () -> Void = {}) {

    // Persist the tick
    if configuration.tickGenerator is ProductionTickGenerator {
      streamPersister?.write(tick)
    }

    // Update location state and sketches
    update(withTick: tick)
    let runtimeTick = StreamData(id: tick.streamId,
                                 type: tick.streamType.rawValue,
                                 timestamp: tick.streamTimestamp,
                                 sdkVersion: SetSDK.instance.version,
                                 data: tick.encodeStreamData()).toJSON()
    runtime.invokeMethod("updateWith", withArguments: [runtimeTick])

    // Update features
    featureManager.update(withTick: tick)

    // Update sketches based on model output
    // TODO: Move to some sort of feedback flow from the net
    updateHomeLabel(fromState: featureManager.state.homeWorkNeuralNet.state.value)
    updateWorkLabel(fromState: featureManager.state.homeWorkNeuralNet.state.value)

    // Update cycles based on model output
    // TODO: Move to some sort of feedback flow from the net
    setCycleInitialAssociation(fromState: featureManager.state.homeWorkNeuralNet.state.value)

    // Notify Dashboard of update
    updateDash.value = ()

    // Check remote handlers
    checkRemoteContextHandlers {

      // Update contexts
      self.contextManager.update()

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
        self.uploadStreamData {
          self.uploadSyncActions(completion: completion)
        }
      }
    }
  }

  private func update(withTick tick: Tick) {

    // Capture gps / wifi summaries, arrival, and departure for post tick type handling
    var arrival: (id: String, date: Date)?
    var tripSummary: TripSummary?
    var departure: (id: String, date: Date)?
    var dwellSummary: DwellSummary?

    // Collect all place (gps + wifi) merges and removals
    var placeMerges: [(updated: String, removed: String)] = []
    var placeRemovals: [String] = []

    // Handle tick type that caused this update
    switch tick.type {
    case .silentPush:
      // Nothing to do
      break
    case .gpsVisit(let event):

      // Update places
      let clustersUpdate = clustersSketch.add(event: event)

      // Update gps location state with cluster merges and removals
      for merged in clustersUpdate.merged {
        gpsLocationState.handle(merged: merged)
        placeMerges.append((merged.updated.id, merged.removed.id))
      }
      for removed in clustersUpdate.removed {
        gpsLocationState.handle(removed: removed)
        placeRemovals.append(removed.id)
      }

      // Combine gps visit event with place additions and update gps location state
      if let added = clustersUpdate.added.first {
        // TODO: write a getParent method on Clusters
        if let parentId = added.predictedParent,
           let parent = clustersSketch.find(byId: parentId) {
          gpsLocationState.update(withEvent: event, cluster: parent)
        } else {
          gpsLocationState.update(withEvent: event, cluster: added)
        }
      }

      // Save segment history
      switch gpsLocationState.currentState.value {
      case .place(let cluster, let begin, let _tripSummary):
        arrival = (cluster.id, begin)
        tripSummary = _tripSummary?.summary
      case .trip(let begin, let from, let _dwellSummary):
        departure = (from.id, begin)
        dwellSummary = _dwellSummary?.summary
      default:
        break
      }

    case .gpsRoute(let point):
      // Add point and tick activities to running trip monitor
      gpsLocationState.tripMonitor.route.append(point)
      if let activityRecords = tick.activityRecords {
        gpsLocationState.tripMonitor.activities.append(contentsOf: activityRecords)
      }

    case .customEvent(let name, let date):
      // Add event to events sketch
      customEventsSketch.add(event: name, date: date)
    }

    // Update wifi locations with place merges and removals
    let wifiLocationsMerges = placeMerges.map { merge in
      return wifiLocations.merge(merge.updated, withId: merge.removed)
    }
    let wifiLocationsMergesMerged = SketchUpdate.merge(wifiLocationsMerges)
    let wifiLocationsRemovals = placeRemovals.map { id in
      return wifiLocations.remove(byAssociation: id)
    }
    let wifiLocationsRemovalsMerged = SketchUpdate.merge(wifiLocationsRemovals)

    // Update wifi location state with place merges and removals
    for merge in wifiLocationsMergesMerged.merged {
      wifiLocationState.handle(merged: merge)
    }
    for removed in wifiLocationsMergesMerged.removed {
      wifiLocationState.handle(removed: removed)
    }
    for merge in wifiLocationsRemovalsMerged.merged {
      wifiLocationState.handle(merged: merge)
    }
    for removed in wifiLocationsRemovalsMerged.removed {
      wifiLocationState.handle(removed: removed)
    }

    // Manually "trigger" a wifi visit event
    if let wifiVisit = wifiVisits.update(withRecord: tick.wifiRecord) {

      switch wifiVisit.action {
      case .arrive:

        // Convert wifi arrival event to gps arrival event
        // TODO: Make helper methods for getting a cluster from wifiVisit and other similar verbose lookups
        if gpsVisits.enabledVariable.value,
           let wifiLocation = wifiLocations.find(byBSSID: wifiVisit.bssid),
           let wifiLocationClusterId = wifiLocation.clusterId,
           let wifiLocationCluster = clustersSketch.find(byId: wifiLocationClusterId) {
          let event = GPSVisitEvent.from(wifiVisitEvent: wifiVisit, cluster: wifiLocationCluster)
          gpsLocationState.update(withEvent: event, cluster: wifiLocationCluster)
        }

        // Update wifi pairs
        let wifiLocationsPairing = wifiLocations.pair(records: wifiVisits.detectedPair)

        // Update wifi location state with pairing merges and removals
        for merge in wifiLocationsPairing.merged {
          wifiLocationState.handle(merged: merge)
          placeMerges.append((merge.updated.id, merge.removed.id))
        }
        for removed in wifiLocationsPairing.removed {
          wifiLocationState.handle(removed: removed)
          // NOTE: Intentionally omitting removals here
        }

        // Update wifi locations
        let wifiLocationsUpdate = wifiLocations.add(event: wifiVisit)

        // Update wifi location state with wifi location merges and removals
        for merge in wifiLocationsUpdate.merged {
          wifiLocationState.handle(merged: merge)
          placeMerges.append((merge.updated.id, merge.removed.id))
        }
        for removed in wifiLocationsUpdate.removed {
          wifiLocationState.handle(removed: removed)
          placeRemovals.append(removed.id)
        }

        // Update wifi locations with known cluster id from gps locations
        if case .place(let known, _, _) = gpsLocationState.currentState.value,
           let wifiRecord = tick.wifiRecord {
          let wifiLocationsAssociation = wifiLocations.add(clusterId: known.id, record: wifiRecord)

          // Update wifi location state with the association merges and removals
          for merge in wifiLocationsAssociation.merged {
            wifiLocationState.handle(merged: merge)
            placeMerges.append((merge.updated.id, merge.removed.id))

          }
          for removed in wifiLocationsAssociation.removed {
            wifiLocationState.handle(removed: removed)
            placeRemovals.append(removed.id)
          }
        }

      case .depart:
        break
      }

      if let wifiLocation = wifiLocations.find(byBSSID: wifiVisit.bssid) {
        wifiLocationState.update(withEvent: wifiVisit, onWifi: wifiLocation)
      }

      // Save segment history
      if !gpsVisits.enabledVariable.value {
        switch wifiLocationState.currentState.value {
        case .place(let location, let begin, let _tripSummary):
          arrival = (location.id, begin)
          tripSummary = _tripSummary?.summary
        case .trip(let begin, let from, let _dwellSummary):
          departure = (from.id, begin)
          dwellSummary = _dwellSummary?.summary
        default:
          break
        }
      }
    }

    // Handle downstream sketch merges
    placeMerges.forEach { merge in
      labelsSketch.merge(merge.updated, withId: merge.removed)
      checkInSketch.merge(merge.updated, withId: merge.removed)
      checkOutSketch.merge(merge.updated, withId: merge.removed)
      weekDaySketch.merge(merge.updated, withId: merge.removed)
      dwellTimesSketch.merge(merge.updated, withId: merge.removed)
      occurrencesSketch.merge(merge.updated, withId: merge.removed)
      homeCyclesSketch.merge(merge.updated, withId: merge.removed)
      workCyclesSketch.merge(merge.updated, withId: merge.removed)
    }
    let transitionsMerges = placeMerges.map { merge in
      return transitionsSketch.merge(merge.updated, withId: merge.removed)
    }
    SketchUpdate.merge(transitionsMerges).merged.forEach { merge in
      durationsSketch.merge(merge.updated.id, withId: merge.removed.id)
    }

    // Handle downstream sketch removals
    placeRemovals.forEach { id in
      labelsSketch.remove(byAssociation: id)
      checkInSketch.remove(byAssociation: id)
      checkOutSketch.remove(byAssociation: id)
      weekDaySketch.remove(byAssociation: id)
      dwellTimesSketch.remove(byAssociation: id)
      occurrencesSketch.remove(byAssociation: id)
      homeCyclesSketch.remove(byAssociation: id)
      workCyclesSketch.remove(byAssociation: id)
    }
    let transitionsRemovals = placeRemovals.map { id in
      return transitionsSketch.remove(id)
    }
    SketchUpdate.merge(transitionsRemovals).removed.forEach { transition in
      durationsSketch.remove(byAssociation: transition.id)
    }

    // Update sketches based on a departure
    if let departure = departure {

      // Update checkout occurrences
      checkOutSketch.add(OccurrencesInput(id: departure.id, date: departure.date, type: .checkouts))
    }

    // Update sketches based on a dwell summary
    if let dwellSummary = dwellSummary {

      // Update dwell time durations
      dwellTimesSketch.add(DurationsInput(id: dwellSummary.placeId, duration: dwellSummary.duration, type: .dwelltimes))

      // Update daily occurrences
      // TODO: Move somewhere?
      let upper = Int(dwellSummary.duration / 300.0) > 0 ? Int(dwellSummary.duration / 300.0) : 0
      let every5Minutes = 0..<upper
      every5Minutes.forEach { fiveMinutes in
        let date = dwellSummary.beginTimestamp.addingTimeInterval(TimeInterval(300 * fiveMinutes))
        let input = OccurrencesInput(id: dwellSummary.placeId, date: date, type: .occurrences)
        occurrencesSketch.add(input)
      }
    }

    // Update sketches based on an arrival
    if let arrival = arrival {

      // Update weekday occurrences
      weekDaySketch.add(OccurrencesInput(id: arrival.id, date: arrival.date, type: .weekdays))

      // Update check-in occurrences
      checkInSketch.add(OccurrencesInput(id: arrival.id, date: arrival.date, type: .checkins))
    }

    // Update sketches based on a trip summary
    if let tripSummary = tripSummary {

      // Add the new transition
      let transitionsAdditions = transitionsSketch.add(TransitionsInput(leftId: tripSummary.leftId,
                                                                        rightId: tripSummary.rightId,
                                                                        value: tripSummary.dwellDuration ?? 0,
                                                                        between: tripSummary.tripDuration,
                                                                        created: tripSummary.rightStart))

      // Update pre-transition duration sketch from trip summary
      if tripSummary.dwellDuration != nil {
        transitionsAdditions.merged.forEach { merge in
          durationsSketch.merge(merge.updated.id, withId: merge.removed.id)
        }
        transitionsAdditions.removed.forEach { transition in
          durationsSketch.remove(byAssociation: transition.id)
        }
        transitionsAdditions.added.forEach { transition in
          durationsSketch.add(DurationsInput(id: transition.id, duration: transition.value, type: .durations))
        }
      }

      // Update cycles
      homeCyclesSketch.add(tripSummary)
      workCyclesSketch.add(tripSummary)
    }

    if let batteryState = tick.batteryState, case .charging = batteryState.value.0 {
      chargingSketch.add(TemporalInput(id: "charging", date: tick.created))
    }
  }

  private func buildJSComponents(completion: @escaping () -> Void) {
    loadLoom { [unowned self] context in
      guard let context = context else {
        completion()
        return
      }
      let persistedData: Data? = self.storage?.retrieveObject(forKey: Storage.Keys.loomState)
      let args = persistedData != nil ? [String(data: persistedData!, encoding: .utf8)] : []
      self.runtime = context.objectForKeyedSubscript("global")
        .objectForKeyedSubscript("runtime")
        .invokeMethod("start", withArguments: args)
      completion()
    }
  }

  private func buildSwiftComponents() {

    // Load last user info
    if let persistedUserInfo: UserInfo = storage?.retrieveObject(forKey: Storage.Keys.userInfo) {
      userInfo = persistedUserInfo
    } else {
      userInfo = UserInfo()
      try? storage?.store(object: userInfo, withKey: Storage.Keys.userInfo)
    }

    // Load tick provider
    applicationStateProvider = ApplicationStateProvider()

    // Load battery state provider
    batteryStateProvider = BatteryStateProvider()

    // Load wifi record provider
    wifiRecordsProvider = WifiRecordsProvider()

    // Load activity record provider
    activityRecordsProvider = ActivityRecordsProvider()

    // Load gps visits
    gpsVisits = GPSVisits(trigger: trigger)

    // Load gps route manager
    gpsRouteManager = GPSRouteManager(trigger: trigger)

    // Load active wifi visits
    wifiVisits = WifiVisits(wifiRecords: storage?.retrieveObject(forKey: Storage.Keys.wifiRecords))

    // Create location states
    let gpsState: GPSLocationState.State? = storage?.retrieveObject(forKey: Storage.Keys.gpsLocationState)
    gpsLocationState = GPSLocationState(state: gpsState, routeProvider: gpsRouteManager)
    let wifiState: WifiLocationState.WifiState? = storage?.retrieveObject(forKey: Storage.Keys.wifiLocationState)
    wifiLocationState = WifiLocationState(state: wifiState)

    // Create sketches
    let clusters: Set<Cluster> = storage?.retrieveObject(forKey: Storage.Keys.clusters) ?? []
    clustersSketch = Clusters(clusters: clusters)

    let wifiLocationsData: Set<WifiLocation>? = storage?.retrieveObject(forKey: Storage.Keys.wifiLocations)
    wifiLocations = WifiLocations(wifiLocations: wifiLocationsData)

    let labels: Set<Label>? = storage?.retrieveObject(forKey: Storage.Keys.labels)
    labelsSketch = Labels(labels: labels)

    let transitions: Set<Transition>? = storage?.retrieveObject(forKey: Storage.Keys.transitions)
    transitionsSketch = Transitions(transitions: transitions)

    let occurrencesHists: Set<Histogram>? = storage?.retrieveObject(forKey: Storage.Keys.occurrencesHistograms)
    occurrencesSketch = Occurrences(histograms: occurrencesHists, type: .occurrences, basis: .day)

    let weekDayHists: Set<Histogram>? = storage?.retrieveObject(forKey: Storage.Keys.weekDayHistograms)
    weekDaySketch = Occurrences(histograms: weekDayHists, type: .weekdays, basis: .weekday)

    let checkInHists: Set<Histogram>? = storage?.retrieveObject(forKey: Storage.Keys.checkInHistograms)
    checkInSketch = Occurrences(histograms: checkInHists, type: .checkins, basis: .day)

    let checkOutHists: Set<Histogram>? = storage?.retrieveObject(forKey: Storage.Keys.checkOutHistograms)
    checkOutSketch = Occurrences(histograms: checkOutHists, type: .checkouts, basis: .day)

    let durationsHists: Set<Histogram>? = storage?.retrieveObject(forKey: Storage.Keys.durationsHistograms)
    durationsSketch = Durations(histograms: durationsHists, type: .durations)

    let dwellTimesHists: Set<Histogram>? = storage?.retrieveObject(forKey: Storage.Keys.dwellTimesHistograms)
    dwellTimesSketch = Durations(histograms: dwellTimesHists, type: .dwelltimes)

    let customEventsHists: Set<Histogram>? = storage?.retrieveObject(forKey: Storage.Keys.customEventsHistograms)
    customEventsSketch = CustomEvents(histograms: customEventsHists)

    let chargingSketchHists: [String: CircularHistogram]? = storage?.retrieveObject(forKey: Storage.Keys.chargingSketch)
    chargingSketch = TemporalHistograms(histograms: chargingSketchHists, basis: .day)

    // Create cycles
    let homeLabel: String? = labelsSketch.find(byText: "home").first.flatMap { $0.association }
    let workLabel: String? = labelsSketch.find(byText: "work").first.flatMap { $0.association }
    let homeCycles: Set<Cycle>? = storage?.retrieveObject(forKey: Storage.Keys.homeCycles)
    let workCycles: Set<Cycle>? = storage?.retrieveObject(forKey: Storage.Keys.workCycles)
    homeCyclesSketch = Cycles(cycles: homeCycles, initialAssociation: homeLabel)
    workCyclesSketch = Cycles(cycles: workCycles, initialAssociation: workLabel)

    // Create feature state
    featureManager = FeatureManager()

    // Create context manager
    contextManager = ContextManager()
  }

  private func saveComponents() {
    // Save clusters
    try? storage?.store(object: clustersSketch.clusters, withKey: Storage.Keys.clusters)

    // Save wifi locations
    try? storage?.store(object: wifiLocations.wifiLocations, withKey: Storage.Keys.wifiLocations)

    // Save labels
    try? storage?.store(object: labelsSketch.labels, withKey: Storage.Keys.labels)

    // Save transitions
    try? storage?.store(object: transitionsSketch.transitions, withKey: Storage.Keys.transitions)

    // Save histograms
    try? storage?.store(object: occurrencesSketch.histograms, withKey: Storage.Keys.occurrencesHistograms)
    try? storage?.store(object: weekDaySketch.histograms, withKey: Storage.Keys.weekDayHistograms)
    try? storage?.store(object: checkInSketch.histograms, withKey: Storage.Keys.checkInHistograms)
    try? storage?.store(object: checkOutSketch.histograms, withKey: Storage.Keys.checkOutHistograms)
    try? storage?.store(object: durationsSketch.histograms, withKey: Storage.Keys.durationsHistograms)
    try? storage?.store(object: dwellTimesSketch.histograms, withKey: Storage.Keys.dwellTimesHistograms)
    try? storage?.store(object: customEventsSketch.histograms, withKey: Storage.Keys.customEventsHistograms)
    try? storage?.store(object: chargingSketch.histograms, withKey: Storage.Keys.chargingSketch)

    // Save cycles
    try? storage?.store(object: homeCyclesSketch.cycles, withKey: Storage.Keys.homeCycles)
    try? storage?.store(object: workCyclesSketch.cycles, withKey: Storage.Keys.workCycles)

    // Save context handlers
    let contextHandlers = contextManager.handlers.map { $1 }
    try? storage?.store(object: contextHandlers, withKey: Storage.Keys.contextHandlers)

    // Save wifi visits records
    try? storage?.store(object: wifiVisits.records, withKey: Storage.Keys.wifiRecords)

    // Save gps location state
    try? storage?.store(object: gpsLocationState.currentState.value, withKey: Storage.Keys.gpsLocationState)

    // Save wifi location state
    try? storage?.store(object: wifiLocationState.currentState.value, withKey: Storage.Keys.wifiLocationState)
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
    syncer?.queue.clear()
    streamPersister?.queue.clear()
  }

  private func queueCreationObservable<T>(forType type: T.Type, andName name: String) -> Observable<PersistentQueue<T>> {
    return Observable<PersistentQueue<T>>.create { [unowned self] observer -> Disposable in
      _ = PersistentQueue<T>(scope: self.configuration.storageScope, name: name) { queue, error in
        if let error = error {
          observer.onError(error)
        }
        observer.onNext(queue)
        observer.onCompleted()
      }
      return Disposables.create()
    }
  }

  @objc private func applicationDidBecomeActive(_ notification: NSNotification) {
    trigger(tickType: .customEvent(name: "app-active", date: now))
  }

  @objc private func applicationDidEnterBackground(_ notification: NSNotification) {
    trigger(tickType: .customEvent(name: "app-inactive", date: now))
  }
}
