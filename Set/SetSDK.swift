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
    return shareUserData && countryCode == "US" && tickGenerator.isSyncable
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
  internal static let internalEvents: [String] = ["app-active"]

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
  internal var placesSketch: Clusters!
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

  // Dashboard helpers
  internal let places: Variable<(Set<Cluster>, SketchUpdate<Cluster>)?> = Variable(nil)
  internal let latestTransition: Variable<(Transition, (Cluster, Cluster))?> = Variable(nil)
  internal let homeCycleUpdated: Variable<Void> = Variable(())
  internal let workCycleUpdated: Variable<Void> = Variable(())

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
      try! realm.write {
        realm.deleteAll()
      }
    }

    TokenData.initialize(realm: realm)
    realmMapper = RealmMapper(realm: realm, persistant: configuration.usePersistence)
    realmSyncer = RealmSyncer(realm: realm, persistant: configuration.usePersistence)
    streamPersister = StreamPersister(realm: realm, persistant: configuration.usePersistence)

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
        if self?.configuration.tickGenerator.isSyncable ?? false {
          self?.setupRealtimeListeners()
        }
        DispatchQueue.main.async {
          self?.running = true
          completion(nil)
        }
      }, onError: { [weak self] error in
        if case NetworkError.statusCode(let response, _) = error, response.statusCode == 401 || response.statusCode == 403 || response.statusCode == 404 {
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
    guard running else {
      return
    }

    // Check remote handlers
    checkRemoteContextHandlers {

      // Update sketches and location states
      self.configuration.tickGenerator.generate(type: type) { tick in
        if self.configuration.tickGenerator.isSyncable {
          self.streamPersister.write(tick)
        }
        self.update(withTick: tick)

        // Update features
        self.featureManager.update(withTick: tick)

        // Update models
        self.homeWorkNeuralNet.update()
        self.durationNeuralNet.update()
        self.passThroughInterpreter.update()

        // Update sketches based on model output
        self.updateHomeLabel(fromState: self.homeWorkNeuralNet.state.value)
        self.updateWorkLabel(fromState: self.homeWorkNeuralNet.state.value)

        // Update cycles based on model output
        self.setCycleInitialAssociation(fromState: self.homeWorkNeuralNet.state.value)

        // Update contexts (always last)
        self.contextManager.update()

        // Send any pending context events to server
        self.uploadContextEvents {
          self.uploadStreamData {
            self.uploadSyncActions(completion: completion)
          }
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

      switch event.action {
        case .arrive:
          // Save segment summary
          tripSummary = gpsLocationState.completedTrip?.summary
        case .depart:
          // Save segment summary
          dwellSummary = gpsLocationState.completedDwell?.summary

          // Feed departure into the duration net as a correction
          // TODO: Validate from wifi dwell too?
          if let gpsDwellSummary = gpsLocationState.completedDwell?.summary {
            durationNeuralNet.validate(with: gpsDwellSummary)
          }
      }

      // Update places
      let clustersUpdate = placesSketch.add(event: event)
      realmMapper.write(clustersUpdate)

      // Update gps location state with cluster merges and removals
      for merged in clustersUpdate.merged {
        gpsLocationState.handleMerge(merged: merged)
        placeMerges.append((merged.updated.id, merged.removed.id))
      }
      for removed in clustersUpdate.removed {
        gpsLocationState.handleRemove(place: removed)
        placeRemovals.append(removed.id)
      }

      // Combine gps visit event with place additions and update gps location state
      if let added = clustersUpdate.added.first {
        // TODO: write a getParent method on Clusters
        if let parentId = added.predictedParent,
           let parent = placesSketch.find(byId: parentId) {
          gpsLocationState.update(withEvent: event, cluster: parent)
        } else {
          gpsLocationState.update(withEvent: event, cluster: added)
        }
      }
      realmMapper.write(gpsLocationState.currentState)

    case .gpsRoute(let point):
      break
    case .customEvent(let name, let date):
      customEventsSketch.add(event: name, date: date)
      eventContextInterpreter.add(event: name)
    }

    // Update wifi locations with place merges and removals
    let wifiLocationsMerge = placeMerges.map { merge in
      return wifiLocations.merge(merge.updated, withId: merge.removed)
    }
    realmMapper.write(wifiLocationsMerge)
    let wifiLocationsRemoval = placeRemovals.map { id in
      return wifiLocations.remove(byAssociation: id)
    }
    realmMapper.write(wifiLocationsRemoval)

    // Manually "trigger" a wifi visit event
    if let wifiVisit = wifiVisits.update(withRecord: tick.wifiRecord) {

      switch wifiVisit.action {
      case .arrive:
        // Save segment summary
        if !gpsVisits.enabledVariable.value {
          tripSummary = wifiLocationState.completedTrip?.summary
        }

        // Convert wifi arrival event to gps arrival event
        // TODO: Make helper methods for getting a cluster from wifiVisit and other similar verbose lookups
        if gpsVisits.enabledVariable.value,
           let wifiLocation = wifiLocations.find(byBSSID: wifiVisit.bssid),
           let wifiLocationClusterId = wifiLocation.clusterId,
           let wifiLocationCluster = placesSketch.find(byId: wifiLocationClusterId) {
          let event = GPSVisitEvent.from(wifiVisitEvent: wifiVisit, cluster: wifiLocationCluster)
          gpsLocationState.update(withEvent: event, cluster: wifiLocationCluster)
          realmMapper.write(gpsLocationState.currentState)
        }

        // Update wifi pairs
        let wifiLocationsPairing = wifiLocations.pair(records: wifiVisits.detectedPair)
        realmMapper.write(wifiLocationsPairing)
        placeMerges.append(contentsOf: wifiLocationsPairing.merged.map { ($0.updated.id, $0.removed.id) })
        placeRemovals.append(contentsOf: wifiLocationsPairing.removed.map { $0.id })

        // Update wifi locations
        let wifiLocationsUpdate = wifiLocations.add(event: wifiVisit)
        realmMapper.write(wifiLocationsUpdate)

        // Update wifi location state with wifi location merges and removals
        for merge in wifiLocationsUpdate.merged {
          wifiLocationState.handleMerge(merge)
          placeMerges.append((merge.updated.id, merge.removed.id))
        }
        for removed in wifiLocationsUpdate.removed {
          wifiLocationState.handleRemove(location: removed)
          placeRemovals.append(removed.id)
        }

        // Update wifi locations with known cluster id from gps locations
        if case .place(let known, _, _) = gpsLocationState.currentState,
           let wifiRecord = tick.wifiRecord {
          let wifiLocationsAssociation = wifiLocations.add(clusterId: known.id, record: wifiRecord)
          realmMapper.write(wifiLocationsAssociation)

          // Update wifi location state with the association merges and removals
          for merge in wifiLocationsAssociation.merged {
            wifiLocationState.handleMerge(merge)
          }
          for removed in wifiLocationsAssociation.removed {
            wifiLocationState.handleRemove(location: removed)
          }
        }
        realmMapper.write(wifiLocationState.currentState)

      case .depart:
        // Save segment summary
        if !gpsVisits.enabledVariable.value {
          dwellSummary = wifiLocationState.completedDwell?.summary
        }
      }
    }

    // Handle downstream sketch merges
    let labelsMerges = placeMerges.map { merge in
      return labelsSketch.merge(merge.updated, withId: merge.removed)
    }
    realmMapper.write(labelsMerges)
    let checkInMerges = placeMerges.map { merge in
      return checkInSketch.merge(merge.updated, withId: merge.removed)
    }
    realmMapper.write(checkInMerges)
    let checkOutMerges = placeMerges.map { merge in
      return checkOutSketch.merge(merge.updated, withId: merge.removed)
    }
    realmMapper.write(checkOutMerges)
    let weekDayMerges = placeMerges.map { merge in
      return weekDaySketch.merge(merge.updated, withId: merge.removed)
    }
    realmMapper.write(weekDayMerges)
    let dwellTimesMerges = placeMerges.map { merge in
      return dwellTimesSketch.merge(merge.updated, withId: merge.removed)
    }
    realmMapper.write(dwellTimesMerges)
    let transitionsMerges = placeMerges.map { merge in
      return transitionsSketch.merge(merge.updated, withId: merge.removed)
    }
    realmMapper.write(transitionsMerges)
    let durationsMerges = SketchUpdate.merge(transitionsMerges).merged.map { merge in
      return durationsSketch.merge(merge.updated.id, withId: merge.removed.id)
    }
    realmMapper.write(durationsMerges)
    let occurrencesMerges = placeMerges.map { merge in
      return occurrencesSketch.merge(merge.updated, withId: merge.removed)
    }
    realmMapper.write(occurrencesMerges)
    let homeCycleMerges = placeMerges.map { merge in
      return homeCyclesSketch.merge(merge.updated, withId: merge.removed)
    }
    realmMapper.write(homeCycleMerges)
    let workCycleMerges = placeMerges.map { merge in
      return workCyclesSketch.merge(merge.updated, withId: merge.removed)
    }
    realmMapper.write(workCycleMerges)

    // Handle downstream sketch removals
    let labelsRemovals = placeRemovals.map { id in
      return labelsSketch.remove(byAssociation: id)
    }
    realmMapper.write(labelsRemovals)
    let checkInRemovals = placeRemovals.map { id in
      return checkInSketch.remove(byAssociation: id)
    }
    realmMapper.write(checkInRemovals)
    let checkOutRemovals = placeRemovals.map { id in
      return checkOutSketch.remove(byAssociation: id)
    }
    realmMapper.write(checkOutRemovals)
    let weekDayRemovals = placeRemovals.map { id in
      return weekDaySketch.remove(byAssociation: id)
    }
    realmMapper.write(weekDayRemovals)
    let dwellTimesRemovals = placeRemovals.map { id in
      return dwellTimesSketch.remove(byAssociation: id)
    }
    realmMapper.write(dwellTimesRemovals)
    let transitionsRemovals = placeRemovals.map { id in
      return transitionsSketch.remove(id)
    }
    realmMapper.write(transitionsRemovals)
    let durationsRemovals = SketchUpdate.merge(transitionsRemovals).removed.map { transition in
      return durationsSketch.remove(byAssociation: transition.id)
    }
    realmMapper.write(durationsRemovals)
    let occurrencesRemovals = placeRemovals.map { id in
      return occurrencesSketch.remove(byAssociation: id)
    }
    realmMapper.write(occurrencesRemovals)
    let homeCycleRemovals = placeRemovals.map { id in
      return homeCyclesSketch.remove(byAssociation: id)
    }
    realmMapper.write(homeCycleRemovals)
    let workCycleRemovals = placeRemovals.map { id in
      return workCyclesSketch.remove(byAssociation: id)
    }
    realmMapper.write(workCycleRemovals)

    // Update sketches based on a dwell summary
    if let dwellSummary = dwellSummary {

      let checkOutAdditions = checkOutSketch.add(OccurrencesInput(id: dwellSummary.placeId,
                                                                  date: dwellSummary.endTimestamp,
                                                                  type: .checkouts))
      realmMapper.write(checkOutAdditions)
      let dwellTimeAdditions = dwellTimesSketch.add(DurationsInput(id: dwellSummary.placeId,
                                                                   duration: dwellSummary.duration,
                                                                   type: .dwelltimes))
      realmMapper.write(dwellTimeAdditions)

      // TODO: Move somewhere?
      let upper = Int(dwellSummary.duration / 300.0) > 0 ? Int(dwellSummary.duration / 300.0) : 0
      let every5Minutes = 0..<upper
      let occurrencesAdditions = every5Minutes.map { fiveMinutes -> (SketchUpdate<Histogram>, SketchUpdate<Bin>) in
        let date = dwellSummary.beginTimestamp.addingTimeInterval(TimeInterval(300 * fiveMinutes))
        let input = OccurrencesInput(id: dwellSummary.placeId, date: date, type: .occurrences)
        return occurrencesSketch.add(input)
      }
      realmMapper.write(occurrencesAdditions)
    }

    // Update sketches based on a trip summary
    if let tripSummary = tripSummary {

      let weekDayAdditions = weekDaySketch.add(OccurrencesInput(id: tripSummary.rightId,
                                                                date: tripSummary.rightStart,
                                                                type: .weekdays))
      realmMapper.write(weekDayAdditions)
      let checkInAdditions = checkInSketch.add(OccurrencesInput(id: tripSummary.rightId,
                                                                date: tripSummary.rightStart,
                                                                type: .checkins))
      realmMapper.write(checkInAdditions)

      // Update pre-transition duration sketch from trip summary
      if let dwellDuration = tripSummary.dwellDuration {
        let transitionsAdditions = transitionsSketch.add(TransitionsInput(leftId: tripSummary.leftId,
                                                                          rightId: tripSummary.rightId,
                                                                          value: dwellDuration,
                                                                          between: tripSummary.tripDuration,
                                                                          created: tripSummary.rightStart))
        realmMapper.write(transitionsAdditions)
        let durationsMerges = transitionsAdditions.merged.map { merge in
          return durationsSketch.merge(merge.updated.id, withId: merge.removed.id)
        }
        realmMapper.write(durationsMerges)
        let durationsRemovals = transitionsAdditions.removed.map { transition in
          return durationsSketch.remove(byAssociation: transition.id)
        }
        realmMapper.write(durationsRemovals)
        let durationsAdditions = transitionsAdditions.added.map { transition in
          return durationsSketch.add(DurationsInput(id: transition.id,
                                                    duration: transition.value,
                                                    type: .durations))
        }
        realmMapper.write(durationsAdditions)
      }

      // Update cycles
      let homeCycleAdditions = homeCyclesSketch.add(tripSummary)
      realmMapper.write(homeCycleAdditions)
      let workCycleAdditions = workCyclesSketch.add(tripSummary)
      realmMapper.write(workCycleAdditions)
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
//    let activityRecords: [ActivityRecord] = realm.objects(RealmActivityRecord.self).map {
//      ActivityRecord(persisted: $0)
//    }
    activityRecordsProvider = ActivityRecordsProvider(activities: [])

    // Load gps visits
    gpsVisits = GPSVisits(trigger: trigger)

    // Load gps route manager
    gpsRouteManager = GPSRouteManager(trigger: trigger)

    // Load active wifi visits
    wifiVisits = WifiVisits(realmMapper: realmMapper)

    // Create location states
    // TODO: Figure out how to load trip route and activities from CoreData
    let state: GPSLocationState.State = realm.object(ofType: RealmState.self, forPrimaryKey: RealmState.keyValue)
      .flatMap({ GPSLocationState.State(persisted: $0) }) ?? .unknown
    gpsLocationState = GPSLocationState(state: state, routeProvider: gpsRouteManager, activityRecordProvider: activityRecordsProvider, tripRoute: [], tripActivities: [])

    let wifiState: WifiLocationState.WifiState = realm.object(ofType: RealmWifiState.self, forPrimaryKey: RealmWifiState.keyValue)
      .flatMap({ WifiLocationState.WifiState(persisted: $0) }) ?? .unknown
    wifiLocationState = WifiLocationState(state: wifiState)

    // Create sketches

    labelsSketch = Labels(labels: Set(realm.objects(RealmLabel.self).map { Label(persisted: $0) }))

    placesSketch = Clusters(clusters: Set(realm.objects(RealmCluster.self).map { Cluster(persisted: $0) }))
    places.value = (placesSketch.clusters, SketchUpdate<Cluster>())

    wifiLocations = WifiLocations(wifiLocations: Set(realm.objects(RealmWifiLocation.self).map { WifiLocation(persisted: $0) }))

    transitionsSketch = Transitions(transitions: Set(realm.objects(RealmTransition.self).map { Transition(persisted: $0) }))
    if let latestTransition = transitionsSketch.transitions.sorted(by: { $0.lastObserved > $1.lastObserved }).first,
      let leftPlace = self.placesSketch.find(byId: latestTransition.leftId),
      let rightPlace = self.placesSketch.find(byId: latestTransition.rightId) {
      self.latestTransition.value = (latestTransition, (leftPlace, rightPlace))
    }

    occurrencesSketch = Occurrences(histograms: Set(realm.objects(RealmHistogram.self)
                                                      .filter("type == %@", Histogram.ContainerType.occurrences.rawValue)
                                                      .map { Histogram(persisted: $0) }), basis: .day)

    weekDaySketch = Occurrences(histograms: Set(realm.objects(RealmHistogram.self)
                                                  .filter("type == %@", Histogram.ContainerType.weekdays.rawValue)
                                                  .map { Histogram(persisted: $0) }), basis: .weekday)

    durationsSketch = Durations(histograms: Set(realm.objects(RealmHistogram.self)
                                                  .filter("type == %@", Histogram.ContainerType.durations.rawValue)
                                                  .map { Histogram(persisted: $0) }))

    dwellTimesSketch = Durations(histograms: Set(realm.objects(RealmHistogram.self)
                                                   .filter("type == %@", Histogram.ContainerType.dwelltimes.rawValue)
                                                   .map { Histogram(persisted: $0) }))

    checkOutSketch = Occurrences(histograms: Set(realm.objects(RealmHistogram.self)
                                                   .filter("type == %@", Histogram.ContainerType.checkouts.rawValue)
                                                   .map { Histogram(persisted: $0) }), basis: .day)

    checkInSketch = Occurrences(histograms: Set(realm.objects(RealmHistogram.self)
                                                  .filter("type == %@", Histogram.ContainerType.checkins.rawValue)
                                                  .map { Histogram(persisted: $0) }), basis: .day)

    customEventsSketch =
      CustomEvents(histograms: Set(realm.objects(RealmHistogram.self)
                                     .filter("type == %@", Histogram.ContainerType.customevents.rawValue)
                                     .map { Histogram(persisted: $0) }))

    // Create cycles
    let allCycles: [Cycle] = realm.objects(RealmCycle.self).map { Cycle(persisted: $0) }

    let homeLabel: String? = labelsSketch.find(byText: "home").first.flatMap { $0.association }
    let homeCycles: [Cycle] = allCycles.filter { $0.association == "home-cycles-sketch" }
    homeCyclesSketch = Cycles(id: "home-cycles-sketch", initialAssociation: homeLabel, cycles: Set(homeCycles))

    let workLabel: String? = labelsSketch.find(byText: "work").first.flatMap { $0.association }
    let workCycles: [Cycle] = allCycles.filter { $0.association == "work-cycles-sketch" }
    workCyclesSketch = Cycles(id: "work-cycles-sketch", initialAssociation: workLabel, cycles: Set(workCycles))

    // Create feature state
    featureManager = FeatureManager()

    // Create net interpreters
    durationNeuralNet = DurationFF5BinNeuralNet(realmMapper: realmMapper, realmSyncer: realmSyncer, featureState: featureManager.state)
    homeWorkNeuralNet = HomeWorkFF2BinNeuralNet(realmMapper: realmMapper, realmSyncer: realmSyncer, featureState: featureManager.state)

    // Create interpreters
    eventContextInterpreter = EventContextInterpreter(realmMapper: realmMapper, featureState: featureManager.state)
    passThroughInterpreter = PassThroughInterpreter(realmSyncer: realmSyncer, featureState: featureManager.state)

    // Create context manager
    let stateCollection = realm.object(ofType: RealmContextStateCollection.self, forPrimaryKey: "context_state")
      .flatMap { ContextStateCollection(persisted: $0) }
    let handlers: [ContextHandler] = realm.objects(RealmContextHandler.self)
      .map { ContextHandler(persisted: $0) }
    contextManager = ContextManager(stateCollection: stateCollection, handlers: handlers)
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
    trigger(tickType: .silentPush)
  }
}

// Feed some internal properties to expose data to the Dashboard app
//--------------------------------------------------------------------------------------

// Make places internally available
//    placesUpdates
//      .subscribe(onNext: { [weak self] update in
//        guard let `self` = self else { return }
//        self.places.value = (self.placesSketch.clusters, update)
//      })
//      .addDisposableTo(disposeBag)

// Expose latest transition
//    transitionsUpdates
//      .getLatest(current: latestTransition.value, places: placesSketch)
//      .subscribe(onNext: { [weak self] latest in
//        self?.latestTransition.value = latest
//      })
//      .addDisposableTo(disposeBag)

// Expose ticks for home and work cycles so the Dashboard can refresh their counts
// TODO: Remove this junk
//    homeCycleUpdates
//      .subscribe(onNext: { [weak self] _ in
//        self?.homeCycleUpdated.value = ()
//      })
//      .disposed(by: disposeBag)
//
//    workCycleUpdates
//      .subscribe(onNext: { [weak self] _ in
//        self?.workCycleUpdated.value = ()
//      })
//      .disposed(by: disposeBag)