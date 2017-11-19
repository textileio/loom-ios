import Foundation
import UIKit
import RealmSwift

internal protocol NowProvider {
  static var now: Date { get }
}

internal struct RealTimeNowProvider: NowProvider {
  static var now: Date {
    return Date()
  }
}

internal struct ManualNowProvider: NowProvider {
  static var currentDate = Date()
  static var now: Date {
    return currentDate
  }
}

internal var nowProvider: NowProvider.Type = RealTimeNowProvider.self

internal var now: Date {
  return nowProvider.now
}

internal func getNow() -> Date {
  return now
}

public struct Configuration {
  public let clientId: String
  public let clientSecret: String
  public let shareUserData: Bool
  internal let userId: String
  internal let bundleId: String?
  internal let countryCode: String?
  internal let tickGenerator: TickGenerator
  internal let network: Network
  internal let usePersistence: Bool
  internal let inMemoryRealm: Bool
  internal let resetRealm: Bool
  internal var syncToServer: Bool {
    return shareUserData && countryCode == "US" && tickGenerator is ProductionTickGenerator
  }
  internal var realmConfig: Realm.Configuration {
    var config = baseRealmConfig
    if inMemoryRealm {
      config.inMemoryIdentifier = userId
    } else {
      config.fileURL = config.fileURL!.deletingLastPathComponent().appendingPathComponent("\(userId).realm")
    }
    return config
  }

  public init(clientId: String, clientSecret: String, shareUserData: Bool = false) {
    let userId = UserId.value
    let bundleId = Bundle.main.bundleIdentifier
    let countryCode = Locale.current.regionCode
    self.init(
      clientId: clientId,
      clientSecret: clientSecret,
      userId: userId,
      shareUserData: shareUserData,
      bundleId: bundleId,
      countryCode: countryCode,
      tickGenerator: ProductionTickGenerator(),
      network: Network(),
      usePersistence: true,
      inMemoryRealm: false,
      resetRealm: false
    )
  }

  internal init(clientId: String,
                clientSecret: String,
                userId: String,
                shareUserData: Bool = false,
                bundleId: String?,
                countryCode: String?,
                tickGenerator: TickGenerator,
                network: Network,
                usePersistence: Bool = true,
                inMemoryRealm: Bool = false,
                resetRealm: Bool = false) {
    self.clientId = clientId
    self.clientSecret = clientSecret
    self.userId = userId
    self.shareUserData = shareUserData
    self.bundleId = bundleId
    self.countryCode = countryCode
    self.tickGenerator = tickGenerator
    self.network = network
    self.usePersistence = usePersistence
    self.inMemoryRealm = inMemoryRealm
    self.resetRealm = resetRealm
  }

  internal func subjectId(forTokenScope tokenScope: TokenScope) -> String? {
    switch tokenScope {
    case .client:
      return clientId
    case .user:
      return userId
    case .none:
      return nil
    }
  }
}

public class SetSDK {

  internal static let triggerMinInterval: TimeInterval = 1.0
  internal static let touchInterval: TimeInterval = 3600.0
  internal static let internalEvents: [String] = ["sdk-launch", "app-active", "app-inactive"]

  public static let instance: SetSDK = SetSDK()

  internal var configuration: Configuration!
  internal var apiClient: SetAPIClient!
  internal var userInfo: UserInfo!

  internal var applicationStateProvider: ApplicationStateProvider!
  internal var batteryStateProvider: BatteryStateProvider!
  internal var wifiRecordsProvider: WifiRecordsProvider!
  internal var activityRecordsProvider: ActivityRecordsProvider!

  internal var gpsVisits: GPSVisits!
  internal var gpsRouteManager: GPSRouteManager!
  internal var wifiVisits: WifiVisits!

  internal var gpsLocationState: GPSLocationState!
  internal var wifiLocationState: WifiLocationState!

  internal var customEventsSketch: CustomEvents!
  internal var clustersSketch: Clusters!
  internal var transitionsSketch: Transitions!
  internal var occurrencesSketch: Occurrences!
  internal var weekDaySketch: Occurrences!
  internal var durationsSketch: Durations!
  internal var dwellTimesSketch: Durations!
  internal var checkOutSketch: Occurrences!
  internal var checkInSketch: Occurrences!
  internal var labelsSketch: Labels!

  internal var homeCyclesSketch: Cycles!
  internal var workCyclesSketch: Cycles!

  internal var wifiLocations: WifiLocations!

  internal var featureManager: FeatureManager!

  internal var durationNeuralNet: DurationFF5BinNeuralNet!
  internal var homeWorkNeuralNet: HomeWorkFF2BinNeuralNet!

  internal var eventContextInterpreter: EventContextInterpreter!
  internal var passThroughInterpreter: PassThroughInterpreter!

  internal var contextManager: ContextManager!

  internal var realm: Realm!
  internal var realmMapper: RealmMapper!
  internal var realmSyncer: RealmSyncer!
  internal var streamPersister: StreamPersister!

  internal let deviceToken: Variable<String?> = Variable(nil)
  internal let userName: Variable<String?> = Variable(nil)

  internal var disposeBag = DisposeBag()

  internal let notifier = Notifier()

  internal let permissionsManager: PermissionsManager = PermissionsManager()

  internal var running = false
  internal var lastTrigger = Date.distantPast
  var added: Int = 0
  var removed: Int = 0

  // Dashboard helpers
  internal let updateDash: Variable<Void> = Variable(())

  fileprivate init() {}

  /**
   Start the SetSDK

   - parameter configuration: a Configuration settings object
   - parameter completion: startup callback

   Example:

       SetSDK.launch(configuration: configuration, completion: completionHandler)
   */
  public func launch(with configuration: Configuration, completion: @escaping (SetError?) -> Void) {
    guard !running else {
      completion(.sdkAlreadyRunning)
      return
    }
    self.configuration = configuration
    self.apiClient = SetAPIClient(configuration: configuration)

    do {
      realm = try Realm(configuration: configuration.realmConfig)
    } catch {
      completion(.internalError)
      running = false
      return
    }

    if configuration.resetRealm {
      deleteComponents()
    }

    TokenData.initialize(realm: realm)
    realmMapper = RealmMapper(realm: realm, persistant: configuration.usePersistence)
    realmSyncer = RealmSyncer(realm: realm,
                              persistant: configuration.usePersistence && configuration.syncToServer)
    streamPersister = StreamPersister(realm: realm,
                                      persistant: configuration.usePersistence && configuration.syncToServer)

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

    serverRegistration
      .subscribe(onNext: { [weak self] _ in
        self?.buildComponents()
        if self?.configuration.tickGenerator is ProductionTickGenerator {
          self?.setupRealtimeListeners()
        }
        DispatchQueue.main.async {
          self?.trigger(tickType: .customEvent(name: "sdk-launch", date: now)) {
            self?.running = true
            completion(nil)
          }
        }
      }, onError: { [weak self] error in
        if case NetworkError.statusCode(let response, _) = error,
           response.statusCode == 401 || response.statusCode == 403 || response.statusCode == 404 {
          completion(.invalidAppToken)
        } else {
          completion(.internalError)
        }
        self?.running = false
      })
      .addDisposableTo(disposeBag)
  }

  /**
   Shutdown the SetSDK

   Example:

       SetSDK.shutDown()
   */
  public func shutDown() {
    gpsVisits.stop()
    gpsRouteManager.stop()
    realm = nil
    realmMapper = nil
    realmSyncer = nil
    streamPersister = nil
    configuration = nil
    apiClient = nil
    featureManager = nil
    contextManager = nil
    durationNeuralNet = nil
    homeWorkNeuralNet = nil
    eventContextInterpreter = nil
    passThroughInterpreter = nil
    disposeBag = DisposeBag()
    running = false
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
      streamPersister.write(tick)
    }

    // Update location state and sketches
    update(withTick: tick)

    // Update features
    featureManager.update(withTick: tick)

    // Update models
    homeWorkNeuralNet.update()
    durationNeuralNet.update()
    passThroughInterpreter.update()

    // Update sketches based on model output
    updateHomeLabel(fromState: homeWorkNeuralNet.state.value)
    updateWorkLabel(fromState: homeWorkNeuralNet.state.value)

    // Update cycles based on model output
    setCycleInitialAssociation(fromState: homeWorkNeuralNet.state.value)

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
    var dwellSummary: DwellSummary?
    var tripSummary: TripSummary?

    // Collect all place (gps + wifi) merges and removals
    var placeMerges: [(updated: String, removed: String)] = []
    var placeRemovals: [String] = []

    // Handle tick type that caused this update
    switch tick.type {
    case .silentPush:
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
      case .place(_, _, let _tripSummary):
        tripSummary = _tripSummary?.summary
      case .trip(_, _, let _dwellSummary):
        dwellSummary = _dwellSummary?.summary

        // Feed departure into the duration net as a correction
        // TODO: Validate from wifi dwell too?
        if let dwellSummary = dwellSummary {
          durationNeuralNet.validate(with: dwellSummary)
        }
      default:
        break
      }

    case .gpsRoute(let point):
      gpsLocationState.tripMonitor.route.append(point)
      if let activityRecords = tick.activityRecords {
        gpsLocationState.tripMonitor.activities.append(contentsOf: activityRecords)
      }
    case .customEvent(let name, let date):
      customEventsSketch.add(event: name, date: date)
      eventContextInterpreter.add(event: name)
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
        case .place(_, _, let _tripSummary):
          tripSummary = _tripSummary?.summary
        case .trip(_, _, let _dwellSummary):
          dwellSummary = _dwellSummary?.summary
        default:
          break
        }
      }
    }

    // Handle downstream sketch merges
    placeMerges.forEach { merge in
      labelsSketch.merge(merge.updated, withId: merge.removed)
    }
    placeMerges.forEach { merge in
      checkInSketch.merge(merge.updated, withId: merge.removed)
    }
    placeMerges.forEach { merge in
      checkOutSketch.merge(merge.updated, withId: merge.removed)
    }
    placeMerges.forEach { merge in
      weekDaySketch.merge(merge.updated, withId: merge.removed)
    }
    placeMerges.forEach { merge in
      dwellTimesSketch.merge(merge.updated, withId: merge.removed)
    }
    let transitionsMerges = placeMerges.map { merge in
      return transitionsSketch.merge(merge.updated, withId: merge.removed)
    }
    SketchUpdate.merge(transitionsMerges).merged.forEach { merge in
      durationsSketch.merge(merge.updated.id, withId: merge.removed.id)
    }
    placeMerges.forEach { merge in
      occurrencesSketch.merge(merge.updated, withId: merge.removed)
    }
    placeMerges.forEach { merge in
      homeCyclesSketch.merge(merge.updated, withId: merge.removed)
    }
    placeMerges.forEach { merge in
      workCyclesSketch.merge(merge.updated, withId: merge.removed)
    }

    // Handle downstream sketch removals
    placeRemovals.forEach { id in
      labelsSketch.remove(byAssociation: id)
    }
    placeRemovals.forEach { id in
      checkInSketch.remove(byAssociation: id)
    }
    placeRemovals.forEach { id in
      checkOutSketch.remove(byAssociation: id)
    }
    placeRemovals.forEach { id in
      weekDaySketch.remove(byAssociation: id)
    }
    placeRemovals.forEach { id in
      dwellTimesSketch.remove(byAssociation: id)
    }
    let transitionsRemovals = placeRemovals.map { id in
      return transitionsSketch.remove(id)
    }
    SketchUpdate.merge(transitionsRemovals).removed.forEach { transition in
      durationsSketch.remove(byAssociation: transition.id)
    }
    placeRemovals.forEach { id in
      occurrencesSketch.remove(byAssociation: id)
    }
    placeRemovals.forEach { id in
      homeCyclesSketch.remove(byAssociation: id)
    }
    placeRemovals.forEach { id in
      workCyclesSketch.remove(byAssociation: id)
    }

    // Update sketches based on a dwell summary
    if let dwellSummary = dwellSummary {
      checkOutSketch.add(OccurrencesInput(id: dwellSummary.placeId, date: dwellSummary.endTimestamp, type: .checkouts))
      dwellTimesSketch.add(DurationsInput(id: dwellSummary.placeId, duration: dwellSummary.duration, type: .dwelltimes))

      // TODO: Move somewhere?
      let upper = Int(dwellSummary.duration / 300.0) > 0 ? Int(dwellSummary.duration / 300.0) : 0
      let every5Minutes = 0..<upper
      every5Minutes.forEach { fiveMinutes in
        let date = dwellSummary.beginTimestamp.addingTimeInterval(TimeInterval(300 * fiveMinutes))
        let input = OccurrencesInput(id: dwellSummary.placeId, date: date, type: .occurrences)
        occurrencesSketch.add(input)
      }
    }

    // Update sketches based on a trip summary
    if let tripSummary = tripSummary {
      weekDaySketch.add(OccurrencesInput(id: tripSummary.rightId, date: tripSummary.rightStart, type: .weekdays))
      checkInSketch.add(OccurrencesInput(id: tripSummary.rightId, date: tripSummary.rightStart, type: .checkins))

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
  }

  private func buildComponents() {

    // Load last user info
    if let persistedUserInfo = realm.object(ofType: RealmUserInfo.self, forPrimaryKey: RealmUserInfo.keyValue) {
      userInfo = UserInfo(persisted: persistedUserInfo)
    } else {
      userInfo = UserInfo()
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
    wifiVisits = WifiVisits(realmMapper: realmMapper)

    // Create location states
    gpsLocationState = GPSLocationState(realmMapper: realmMapper, routeProvider: gpsRouteManager)
    wifiLocationState = WifiLocationState(realmMapper: realmMapper)

    // Create sketches
    clustersSketch = Clusters(clusters: Set(realm.objects(RealmCluster.self).map {
      Cluster(persisted: $0)
    }))
    wifiLocations = WifiLocations(realmMapper: realmMapper)
    labelsSketch = Labels(realmMapper: realmMapper)
    transitionsSketch = Transitions(realmMapper: realmMapper)
    occurrencesSketch = Occurrences(realmMapper: realmMapper, type: .occurrences, basis: .day)
    weekDaySketch = Occurrences(realmMapper: realmMapper, type: .weekdays, basis: .weekday)
    checkInSketch = Occurrences(realmMapper: realmMapper, type: .checkins, basis: .day)
    checkOutSketch = Occurrences(realmMapper: realmMapper, type: .checkouts, basis: .day)
    durationsSketch = Durations(realmMapper: realmMapper, type: .durations)
    dwellTimesSketch = Durations(realmMapper: realmMapper, type: .dwelltimes)
    customEventsSketch = CustomEvents(realmMapper: realmMapper)

    // Create cycles
    let homeLabel: String? = labelsSketch.find(byText: "home").first.flatMap { $0.association }
    let workLabel: String? = labelsSketch.find(byText: "work").first.flatMap { $0.association }
    homeCyclesSketch = Cycles(realmMapper: realmMapper, id: "home-cycles-sketch", initialAssociation: homeLabel)
    workCyclesSketch = Cycles(realmMapper: realmMapper, id: "work-cycles-sketch", initialAssociation: workLabel)

    // Create feature state
    featureManager = FeatureManager()

    // Create net interpreters
    durationNeuralNet = DurationFF5BinNeuralNet(realmMapper: realmMapper, realmSyncer: realmSyncer, featureState: featureManager.state)
    homeWorkNeuralNet = HomeWorkFF2BinNeuralNet(realmMapper: realmMapper, realmSyncer: realmSyncer, featureState: featureManager.state)

    // Create interpreters
    eventContextInterpreter = EventContextInterpreter(realmMapper: realmMapper, featureState: featureManager.state)
    passThroughInterpreter = PassThroughInterpreter(realmSyncer: realmSyncer, featureState: featureManager.state)

    // Create context manager
    contextManager = ContextManager()
  }

  private func saveComponents() {
    guard configuration.usePersistence else {
      return
    }
    try! realm.write {

      // Save clusters
      realm.delete(realm.objects(RealmCluster.self))
      for obj in clustersSketch.clusters {
        realm.add(obj.persistableRepresentation, update: true)
      }

      // Save wifi locations
      realm.delete(realm.objects(RealmWifiLocation.self))
      for obj in wifiLocations.wifiLocations {
        realm.add(obj.persistableRepresentation, update: true)
      }

      // Save labels
      realm.delete(realm.objects(RealmLabel.self))
      for obj in labelsSketch.labels {
        realm.add(obj.persistableRepresentation, update: true)
      }

      // Save transitions
      realm.delete(realm.objects(RealmTransition.self))
      for obj in transitionsSketch.transitions {
        realm.add(obj.persistableRepresentation, update: true)
      }

      // Save histograms
      realm.delete(realm.objects(RealmHistogram.self))
      realm.delete(realm.objects(RealmBin.self))
      for obj in occurrencesSketch.histograms {
        realm.add(obj.persistableRepresentation, update: true)
        for bin in obj.bins {
          realm.add(bin.persistableRepresentation, update: true)
        }
      }
      for obj in weekDaySketch.histograms {
        realm.add(obj.persistableRepresentation, update: true)
        for bin in obj.bins {
          realm.add(bin.persistableRepresentation, update: true)
        }
      }
      for obj in checkInSketch.histograms {
        realm.add(obj.persistableRepresentation, update: true)
        for bin in obj.bins {
          realm.add(bin.persistableRepresentation, update: true)
        }
      }
      for obj in checkOutSketch.histograms {
        realm.add(obj.persistableRepresentation, update: true)
        for bin in obj.bins {
          realm.add(bin.persistableRepresentation, update: true)
        }
      }
      for obj in durationsSketch.histograms {
        realm.add(obj.persistableRepresentation, update: true)
        for bin in obj.bins {
          realm.add(bin.persistableRepresentation, update: true)
        }
      }
      for obj in dwellTimesSketch.histograms {
        realm.add(obj.persistableRepresentation, update: true)
        for bin in obj.bins {
          realm.add(bin.persistableRepresentation, update: true)
        }
      }
      for obj in customEventsSketch.histograms {
        realm.add(obj.persistableRepresentation, update: true)
        for bin in obj.bins {
          realm.add(bin.persistableRepresentation, update: true)
        }
      }

      // Save cycles
      realm.delete(realm.objects(RealmCycle.self))
      for obj in homeCyclesSketch.cycles {
        realm.add(obj.persistableRepresentation, update: true)
      }
      for obj in workCyclesSketch.cycles {
        realm.add(obj.persistableRepresentation, update: true)
      }

      // Save context handlers
      realm.delete(realm.objects(RealmContextHandler.self))
      for (_, obj) in contextManager.handlers {
        realm.add(obj.persistableRepresentation, update: true)
      }

      // Save wifi visits records
      realm.delete(realm.objects(RealmWifiRecords.self))
      if let wifiVisitsRecords = wifiVisits.records {
        realm.add(wifiVisitsRecords.persistableRepresentation, update: true)
      }

      // Save gps location state
      realm.delete(realm.objects(RealmGPSState.self))
      realm.add(gpsLocationState.currentState.value.persistableRepresentation, update: true)

      // Save wifi location state
      realm.delete(realm.objects(RealmWifiState.self))
      realm.add(wifiLocationState.currentState.value.persistableRepresentation, update: true)
    }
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

  @objc private func applicationDidBecomeActive(_ notification: NSNotification) {
    trigger(tickType: .customEvent(name: "app-active", date: now))
  }

  @objc private func applicationDidEnterBackground(_ notification: NSNotification) {
    trigger(tickType: .customEvent(name: "app-inactive", date: now))
  }

  // Delete all realm objects excluding:
  // - Token
  // - RealmUserInfo
  // - RealmContextHandler*
  // - RealmContext*
  // - RealmCondition*
  // * Don't delete these because they won't be reloaded from the server until
  //   a silent push comes through or last seen is updated (every hour)
  private func deleteComponents() {
    try! realm.write {
      realm.delete(realm.objects(RealmWifiRecords.self))
      realm.delete(realm.objects(RealmWifiLocation.self))
      realm.delete(realm.objects(RealmWifiTripSummary.self))
      realm.delete(realm.objects(RealmWifiDwellSummary.self))
      realm.delete(realm.objects(RealmWifiState.self))
      realm.delete(realm.objects(RealmLabel.self))
      realm.delete(realm.objects(RealmCluster.self))
      realm.delete(realm.objects(RealmCycle.self))
      realm.delete(realm.objects(RealmBin.self))
      realm.delete(realm.objects(RealmHistogram.self))
      realm.delete(realm.objects(RealmTransition.self))
      realm.delete(realm.objects(RealmFeature.self))
      realm.delete(realm.objects(RealmFeatureCollection.self))
      realm.delete(realm.objects(RealmInterpreterLog.self))
      realm.delete(realm.objects(RealmLayerData.self))
      realm.delete(realm.objects(RealmEventContextData.self))
      realm.delete(realm.objects(RealmOptimizerData.self))
      realm.delete(realm.objects(RealmGPSTripSummary.self))
      realm.delete(realm.objects(RealmGPSDwellSummary.self))
      realm.delete(realm.objects(RealmActivityRecord.self))
      realm.delete(realm.objects(RealmGPSState.self))
      realm.delete(realm.objects(RealmBounds.self))
      realm.delete(realm.objects(RealmContextState.self))
      realm.delete(realm.objects(RealmPlaceContextState.self))
      realm.delete(realm.objects(RealmTripContextState.self))
      realm.delete(realm.objects(RealmContextStateCollection.self))
      realm.delete(realm.objects(RealmContextEvent.self))
      realm.delete(realm.objects(SyncAction.self))
      realm.delete(realm.objects(StreamData.self))
    }
  }
}
