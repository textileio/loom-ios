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
  internal var transitionLogsSketch: TransitionLogs!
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

  internal let pendingDeviceToken: Variable<String?> = Variable(nil)
  internal let userName: Variable<String?> = Variable(nil)
  internal let latestUserInfo: Variable<UserInfo> = Variable(UserInfo())
  internal let places: Variable<(Set<Cluster>, SketchUpdate<Cluster>)?> = Variable(nil)
  internal let latestTransition: Variable<(Transition, (Cluster, Cluster))?> = Variable(nil)
  internal let homeCycleUpdated: Variable<Void> = Variable(())
  internal let workCycleUpdated: Variable<Void> = Variable(())
  internal let locationEnabled = Variable(false)

  internal var realm: Variable<Realm?> = Variable(nil)

  internal var disposeBag = DisposeBag()

  internal let notifier = Notifier()

  internal lazy private(set) var permissionsManager: PermissionsManager = PermissionsManager(userInfo: self.latestUserInfo)

  internal var running = false

  internal let pushReceived = PublishSubject<Void>()

  fileprivate var updatables: [Updatable] = []

  fileprivate init() {}

  internal func registeredForPushNotifications(withToken token: String) {
    pendingDeviceToken.value = token
  }

  internal func trigger(tickType type: TickType, completion: @escaping () -> Void = {}) {
    guard running else {
      return
    }

    // Check remote handlers
    checkRemoteContextHandlers {

      // Update sketches and location states
      self.configuration.tickGenerator.generate(type: type) { tick in
        self.update(withTick: tick)

        // Update features
        self.featureManager.update(withTick: tick)

        // Update models
        self.homeWorkNeuralNet.update()
        self.durationNeuralNet.update()
        self.passThroughInterpreter.update()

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
      realm.value = try Realm(configuration: configuration.realmConfig)
    } catch {
      completion(.internalError)
      running = false
      return
    }

    if configuration.resetRealm {
      try! realm.value?.write {
        realm.value?.deleteAll()
      }
    }

    TokenData.initialize(realm: realm.value!)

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
        self?.start() // TODO: production only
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
    updatables.removeAll()
    gpsVisits.stop()
    gpsRouteManager.stop()
    realm.value = nil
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

  private func update(withTick tick: Tick) {

    // Collect all place (gps + wifi) merges and removals
    var placeMerges: [(updated: String, removed: String)] = []
    var placeRemovals: [String] = []

    //---------- Handle tick type specific updates ----------//

    var clustersUpdate = SketchUpdate<Cluster>()
    var wifiLocationsMerge = SketchUpdate<WifiLocation>()
    var wifiLocationsRemoval = SketchUpdate<WifiLocation>()

    var gpsVisit: GPSVisitEvent?
    switch tick.type {
    case .gpsVisit(let event):
      gpsVisit = event

      // Update places
      clustersUpdate = placesSketch.add(event: event)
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
          gpsLocationState.update(withEvent: event, onPlace: parent)
        } else {
          gpsLocationState.update(withEvent: event, onPlace: added)
        }
      }

      // Update wifi locations with place merges and removals
      wifiLocationsMerge = SketchUpdate.merge(
        placeMerges.map { merge in
          return wifiLocations.merge(merge.updated, withId: merge.removed)
        }
      )
      wifiLocationsRemoval = SketchUpdate.merge(
        placeRemovals.map { id in
          return wifiLocations.remove(byAssociation: id)
        }
      )

//      switch event.action {
//      case .arrive(let time): break
//
//      case .depart(let arrivalTime, let departureTime):
//
//      }

    case .gpsRoute(let point):
      break
    case .silentPush:
      break
    case .customEvent(let name):
      break
    }

    //---------- Handle stream data updates ----------//

    // Manually "trigger" a wifi visit event
    let wifiVisit = wifiVisits.update(withRecord: tick.wifiRecord)

    // Update wifi pairs
    let wifiLocationsPairing: SketchUpdate<WifiLocation> = wifiLocations.pair(records: wifiVisits.detectedPair)
    placeMerges.append(contentsOf: wifiLocationsPairing.merged.map { ($0.updated.id, $0.removed.id) })
    placeRemovals.append(contentsOf: wifiLocationsPairing.removed.map { $0.id })

    // Update wifi locations
    var wifiLocationsUpdate = SketchUpdate<WifiLocation>()
    var wifiLocationsAssociation = SketchUpdate<WifiLocation>()
    if let wifiRecords = wifiVisits.records {

      // Update gps location state via wifi location state
      if gpsVisits.enabledVariable.value,
         let wifiLocation = wifiLocations.find(byBSSID: wifiRecords.arrival.bssid),
         let wifiLocationPlaceId = wifiLocation.clusterId, // our connected wifi has a gps location
         let wifiLocationPlace = placesSketch.find(byId: wifiLocationPlaceId) { // our place is known
        let event = gpsLocationState.arrivalVia(wifiRecord: wifiRecords.arrival, toPlace: wifiLocationPlace)
        gpsLocationState.update(withEvent: event, onPlace: wifiLocationPlace)
      }

      // Add new wifi record to locations
      wifiLocationsUpdate = wifiLocations.add(record: wifiRecords.latest)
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
        wifiLocationsAssociation = wifiLocations.add(clusterId: known.id, wifi: wifiRecord)
        for merge in wifiLocationsAssociation.merged {
          wifiLocationState.handleMerge(merge)
        }
        for removed in wifiLocationsAssociation.removed {
          wifiLocationState.handleRemove(location: removed)
        }
      }
    }

    // Handle downstream sketch merges
    let labelsMerge: SketchUpdate<Label> = SketchUpdate.merge(
      placeMerges.map { merge in
        return labelsSketch.merge(merge.updated, withId: merge.removed)
      }
    )
    let checkInMerge: (SketchUpdate<Histogram>, SketchUpdate<Bin>) = SketchUpdate.merge(
      placeMerges.map { merge in
        return checkInSketch.merge(merge.updated, withId: merge.removed)
      }
    )
    let checkOutMerge: (SketchUpdate<Histogram>, SketchUpdate<Bin>) = SketchUpdate.merge(
      placeMerges.map { merge in
        return checkOutSketch.merge(merge.updated, withId: merge.removed)
      }
    )
    let weekDayMerge: (SketchUpdate<Histogram>, SketchUpdate<Bin>) = SketchUpdate.merge(
      placeMerges.map { merge in
        return weekDaySketch.merge(merge.updated, withId: merge.removed)
      }
    )
    let dwellTimesMerge: (SketchUpdate<Histogram>, SketchUpdate<Bin>) = SketchUpdate.merge(
      placeMerges.map { merge in
        return dwellTimesSketch.merge(merge.updated, withId: merge.removed)
      }
    )
    let transitionsMerge: SketchUpdate<Transition> = SketchUpdate.merge(
      placeMerges.map { merge in
        return transitionsSketch.merge(merge.updated, with: merge.removed)
      }
    )
    let occurrencesMerge: (SketchUpdate<Histogram>, SketchUpdate<Bin>) = SketchUpdate.merge(
      placeMerges.map { merge in
        return occurrencesSketch.merge(merge.updated, withId: merge.removed)
      }
    )
    let homeCycleMerge: SketchUpdate<Cycle> = SketchUpdate.merge(
      placeMerges.map { merge in
        return homeCyclesSketch.merge(merge.updated, withId: merge.removed)
      }
    )
    let workCycleMerge: SketchUpdate<Cycle> = SketchUpdate.merge(
      placeMerges.map { merge in
        return workCyclesSketch.merge(merge.updated, withId: merge.removed)
      }
    )

    // Handle downstream sketch removals
    let labelsRemoval: SketchUpdate<Label> = SketchUpdate.merge(
      placeRemovals.map { id in
        return labelsSketch.remove(byAssociation: id)
      }
    )
    let checkInRemoval: (SketchUpdate<Histogram>, SketchUpdate<Bin>) = SketchUpdate.merge(
      placeRemovals.map { id in
        return checkInSketch.remove(byAssociation: id)
      }
    )
    let checkOutRemoval: (SketchUpdate<Histogram>, SketchUpdate<Bin>) = SketchUpdate.merge(
      placeRemovals.map { id in
        return checkOutSketch.remove(byAssociation: id)
      }
    )
    let weekDayRemoval: (SketchUpdate<Histogram>, SketchUpdate<Bin>) = SketchUpdate.merge(
      placeRemovals.map { id in
        return weekDaySketch.remove(byAssociation: id)
      }
    )
    let dwellTimesRemoval: (SketchUpdate<Histogram>, SketchUpdate<Bin>) = SketchUpdate.merge(
      placeRemovals.map { id in
        return dwellTimesSketch.remove(byAssociation: id)
      }
    )
    let transitionsRemoval: SketchUpdate<Transition> = SketchUpdate.merge(
      placeRemovals.map { id in
        return transitionsSketch.remove(id)
      }
    )
    let occurrencesRemoval: (SketchUpdate<Histogram>, SketchUpdate<Bin>) = SketchUpdate.merge(
      placeRemovals.map { id in
        return occurrencesSketch.remove(byAssociation: id)
      }
    )
    let homeCycleRemoval: SketchUpdate<Cycle> = SketchUpdate.merge(
      placeRemovals.map { id in
        return homeCyclesSketch.remove(byAssociation: id)
      }
    )
    let workCycleRemoval: SketchUpdate<Cycle> = SketchUpdate.merge(
      placeRemovals.map { id in
        return workCyclesSketch.remove(byAssociation: id)
      }
    )

    // Get active dwell and trip summaries from gps or wifi location state
    // when a visit event is present
    var dwellSummary: DwellSummary?
    var tripSummary: TripSummary?
    if let gpsVisit = gpsVisit {
      switch gpsVisit.action {
      case .arrive:
        tripSummary = gpsLocationState.completedTrip?.summary
      case .depart:
        dwellSummary = gpsLocationState.completedDwell?.summary
      }
    } else if let wifiVisit = wifiVisit, !gpsVisits.enabledVariable.value {
      switch wifiVisit.action {
      case .arrive:
        tripSummary = wifiLocationState.completedTrip?.summary
      case .depart:
        dwellSummary = wifiLocationState.completedDwell?.summary
      }
    }

    // Update sketches based on a dwell summary
    if let dwellSummary = dwellSummary {

      let checkOutAddition: (SketchUpdate<Histogram>, SketchUpdate<Bin>) =
        checkOutSketch.add(OccurrencesInput(id: dwellSummary.placeId,
                                            date: dwellSummary.endTimestamp,
                                            type: .checkouts))

      let dwellTimeAddition: (SketchUpdate<Histogram>, SketchUpdate<Bin>) =
        dwellTimesSketch.add(DurationsInput(id: dwellSummary.placeId,
                                            duration: dwellSummary.duration,
                                            type: .dwelltimes))

      let upper = Int(dwellSummary.duration / 300.0) > 0 ? Int(dwellSummary.duration / 300.0) : 0
      let every5Minutes = 0..<upper
      let occurrencesAdditions: [(SketchUpdate<Histogram>, SketchUpdate<Bin>)] =
        every5Minutes.map { fiveMinutes -> (SketchUpdate<Histogram>, SketchUpdate<Bin>) in
          let date = dwellSummary.beginTimestamp.addingTimeInterval(TimeInterval(300 * fiveMinutes))
          let input = OccurrencesInput(id: dwellSummary.placeId, date: date, type: .occurrences)
          return occurrencesSketch.add(input)
        }
      let occurrencesAddition: (SketchUpdate<Histogram>, SketchUpdate<Bin>) =
        SketchUpdate.merge(occurrencesAdditions)
    }

    // Update sketches based on a trip summary
    if let tripSummary = tripSummary {

      let weekDayAddition: (SketchUpdate<Histogram>, SketchUpdate<Bin>) =
        weekDaySketch.add(OccurrencesInput(id: tripSummary.rightId,
                                           date: tripSummary.rightStart,
                                           type: .weekdays))

      let checkInAddition: (SketchUpdate<Histogram>, SketchUpdate<Bin>) =
        checkInSketch.add(OccurrencesInput(id: tripSummary.rightId,
                                           date: tripSummary.rightStart,
                                           type: .checkins))

      if let dwellDuration = tripSummary.dwellDuration {
        let transitionsAddition: SketchUpdate<Transition> =
          transitionsSketch.add(TransitionsInput(leftId: tripSummary.leftId,
                                                 rightId: tripSummary.rightId,
                                                 value: dwellDuration,
                                                 between: tripSummary.tripDuration,
                                                 created: tripSummary.rightStart))
      }
    }

  }

  // TODO: stop method
  private func start() {

    // Wire together all the components via Observalbes
    //---------------------------------------------------------------------------------------

//    let locationData = configuration.routeProvider.locationData
//      .observeOn(MainScheduler.instance)
//      .share()
//
//    let visitsEvents = configuration.visitsProvider.events
//      .observeOn(MainScheduler.instance)
//      .share()

//    // 🍁
//    let placesUpdates = visitsEvents
//      .updateSketch(places: placesSketch)
//      .share()

//    // Combine visits arrive/depart with places additions, update LocationState
//    let visitsAndPlaces = Observable.zip(visitsEvents, placesUpdates) { visitEvent, placeUpdate in
//        return (visitEvent, placeUpdate.added.first!)
//      }
//      .map { [unowned self] event, cluster -> (VisitsEvent, Cluster) in
//        if let parentId = cluster.predictedParent, let parent = self.placesSketch.find(byId: parentId) {
//          return (event, parent)
//        } else {
//          return (event, cluster)
//        }
//      }

//    // Update LocationState with Places merges
//    placesUpdates
//      .flatMap { Observable.from($0.merged) }
//      .bind(onNext: locationState.handleMerge)
//      .disposed(by: disposeBag)
//
//    // Update LocationState with Places removals
//    placesUpdates
//      .flatMap { Observable.from($0.removed) }
//      .bind(onNext: locationState.handleRemove)
//      .disposed(by: disposeBag)

//    // MUST HAPPEN AFTER PLACE MERGE AND REMOVALS
//    visitsAndPlaces.bind(onNext: locationState.update).disposed(by: disposeBag)

//    // Monitor wifi arrivals under gps
//    configuration.wifiVisitsProvider.arrivalWifiRecord.asObservable()
//      .withLatestFrom(configuration.visitsProvider.enabled) { ($0, $1) }
//      .convertWifiArrivals(wifiLocations: wifiLocations, placesSketch: placesSketch)
//      .bind(onNext: self.locationState.update)
//      .disposed(by: disposeBag)

//    let wifiLocationPairings = configuration.wifiVisitsProvider.detectedPairs.asObservable()
//      .filter { $0 != nil }.map { $0! }
//      .updatePairs(wifiLocations: wifiLocations)
//      .share()

//    let wifiLocationMerges = placesUpdates
//      .syncMerges(to: wifiLocations)
//      .share()
//
//    let wifiLocationRemovals = placesUpdates
//      .syncRemovals(to: wifiLocations)
//      .share()

//    // Update our wifi locations
//    let wifiLocationAdditions = configuration.wifiVisitsProvider.latestWifiRecord.asObservable()
//      .filter { $0 != nil }.map { $0! }
//      .updateSketch(wifiLocations: wifiLocations)
//      .share()
//
//    /// This method will just update WifiLocations with clusterId matches driven by GPS visits
//    let wifiLocationAssociations = visitsAndPlaces
//      .map({ (_, cluster) -> (clusterId: String, wifi: WifiRecord)? in
//        guard
//          let network = configuration.wifiVisitsProvider.getCurrentNetwork()
//          else {
//          return nil
//        }
//        let wifiRecord = WifiRecord(bssid: network.bssid, ssid: network.ssid, recordDate: now)
//        let clusterId = cluster.predictedParent ?? cluster.id
//        return (clusterId: clusterId, wifi: wifiRecord)
//      })
//      .filter { $0 != nil }.map { $0! }
//      .updateSketch(wifiLocations: wifiLocations)
//      .share()

//    // These all come from places updates directly, so should never contradict merges/deletes of them
//    // These are not Sync safe, all downstream sketches should not listen to them
//    let wifiLocationSyncs = Observable.of(wifiLocationMerges, wifiLocationRemovals, wifiLocationAssociations)
//      .merge()
//      .share()
//
//    /// These are sync safe, so all downstream sketches can listen to them safely
//    let wifiLocationUpdates = Observable.of(wifiLocationAdditions, wifiLocationPairings)
//      .merge()
//      .share()

//    // Update wifiLocationState merges with WifiLocation updates and syncs
//    Observable.of(wifiLocationUpdates, wifiLocationSyncs).merge()
//      .flatMap { Observable.from($0.merged) }
//      .bind(onNext: wifiLocationState.handleMerge)
//      .disposed(by: disposeBag)
//
//    // Update wifiLocationState removals with WifiLocation updates and syncs
//    Observable.of(wifiLocationUpdates, wifiLocationSyncs).merge()
//      .flatMap { Observable.from($0.removed) }
//      .bind(onNext: wifiLocationState.handleRemove)
//      .disposed(by: disposeBag)

//    let wifiVisitEvents = configuration.wifiVisitsProvider.wifiVisitEvents.share()
//    wifiVisitEvents
//      .bind(onNext: { event in
//        if let wifiLocation = self.wifiLocations.find(byBSSID: event.bssid) {
//          self.wifiLocationState.update(withEvent: event, onWifi: wifiLocation)
//        }
//      }).disposed(by: disposeBag)
//
//    // Create versions of wifi trips and dwells that don't send any data
//    // when the GPS based visits provider is enabled
//    let gpsToggledWifiTrips = wifiLocationState.completedTrips
//      .withLatestFrom(configuration.visitsProvider.enabled) { ($0, $1) }
//      .filter { !$0.1 }
//      .map { $0.0 }
//      .share()
//    let gpsToggledWifiDwells = wifiLocationState.completedDwells
//      .withLatestFrom(configuration.visitsProvider.enabled) { ($0, $1) }
//      .filter { !$0.1 }
//      .map { $0.0 }
//      .share()
//
//    let genericTrips = Observable
//      .of(
//        locationState.completedTrips.map { $0.summary },
//        gpsToggledWifiTrips.map { $0.summary }
//      )
//      .merge()
//      .share()
//
//    let genericDwells = Observable
//      .of(
//        locationState.completedDwells.map { $0.summary },
//        gpsToggledWifiDwells.map { $0.summary }
//      )
//      .merge()
//      .share()
//
//    let genericMerges = Observable.of(
//      placesUpdates.map { $0.merged.map { (updated: $0.updated.id, removed: $0.removed.id) } },
//      wifiLocationUpdates.map { $0.merged.map { (updated: $0.updated.id, removed: $0.removed.id) }}
//    ).merge().share()
//
//    let genericRemovals = Observable.of(
//      placesUpdates.map { $0.removed.map { $0.id } },
//      wifiLocationUpdates.map { $0.removed.map { $0.id } }
//    ).merge().share()
//
//    // Merge labels
//    let labelMerges = genericMerges
//      .syncMerges(to: labelsSketch)
//      .share()
//
//    let labelRemovals = genericRemovals
//      .syncRemovals(to: labelsSketch)
//      .share()

//    // Maintain the transition logs sketch
//    let transitionLogsMerges = genericMerges
//      .syncMerges(to: transitionLogsSketch)
//      .share()
//    let transitionLogsRemovals = placesUpdates
//      .syncRemovals(to: transitionLogsSketch)
//      .share()
//
//    let transitionLogsAdditions = genericTrips
//      .updateSketch(transitionLogs: transitionLogsSketch)
//      .share()
//
//    // 🍁
//    let transitionLogsUpdates = Observable.of(transitionLogsMerges, transitionLogsRemovals, transitionLogsAdditions)
//      .merge()
//      .share()

    // Maintain checkouts sketch
//    let checkOutMerges = genericMerges
//      .syncMerges(to: checkOutSketch)
//      .share()
//    let checkOutAdditions = genericDwells
//      .syncOccurrence(to: checkOutSketch, forType: .checkouts)
//      .share()
    // 🍁
//    let checkOutUpdates = Observable.of(checkOutMerges, checkOutAdditions)
//      .merge()
//      .share()

    // Maintain the weekday sketch -- trip summary
//    let weekDayMerges = genericMerges
//      .syncMerges(to: weekDaySketch)
//      .share()
//    let weekDayAdditions = genericTrips
//      .syncOccurrence(to: weekDaySketch, forType: .weekdays)
//      .share()
    // 🍁
//    let weekDayUpdates = Observable.of(weekDayMerges, weekDayAdditions)
//      .merge()
//      .share()

    // Maintain checkins sketch
//    let checkInMerges = genericMerges
//      .syncMerges(to: checkInSketch)
//      .share()
//    let checkInAdditions = genericTrips
//      .syncOccurrence(to: checkInSketch, forType: .checkins)
//      .share()
    // 🍁
//    let checkInUpdates = Observable.of(checkInMerges, checkInAdditions)
//      .merge()
//      .share()

    // Maintain dwelltimes sketch
//    let dwellTimeMerges = genericMerges
//      .syncMerges(to: dwellTimesSketch)
//      .share()
//    let dwellTimeRemovals = placesUpdates
//      .syncRemovals(to: dwellTimesSketch)
//      .share()
//    let dwellTimeAdditions = genericDwells
//      .syncDuration(to: dwellTimesSketch)
//      .share()
    // 🍁
//    let dwellTimeUpdates = Observable.of(dwellTimeMerges, dwellTimeRemovals, dwellTimeAdditions)
//      .merge()
//      .share()

    // Maintain transitions sketch
//    let transitionsAdditions = genericTrips
//      .updateSketch(transitions: transitionsSketch)
//      .share()
//    let transitionsMerges = genericMerges
//      .syncMerges(to: transitionsSketch)
//      .share()
//    let transitionsRemovals = placesUpdates
//      .syncRemovals(to: transitionsSketch)
//      .share()
//    let transitionsUpdates = Observable.of(transitionsAdditions, transitionsMerges, transitionsRemovals)
//      .merge()
//      .share()

    // Maintain the occurrences sketch
//    let occurrencesMerges = genericMerges
//      .syncMerges(to: occurrencesSketch)
//      .share()
//    let occurrencesRemovals = placesUpdates
//      .syncRemovals(to: occurrencesSketch)
//      .share()
//    let occurrencesAdditions = genericDwells
//      .syncAdditions(to: occurrencesSketch, forType: .occurrences)
//      .share()
    // 🍁
//    let occurrencesUpdates = Observable.of(occurrencesMerges, occurrencesRemovals, occurrencesAdditions)
//      .merge()
//      .share()

    // 🍁 Maintain the durations sketch
    let durationsUpdates = transitionsUpdates
      .updateSketch(durations: durationsSketch)
      .share()

    // 🍁 Feed departure into the net as a correction
    // TODO: Validate from wifi dwell too?
    let durationNeuralNetValidations = locationState.completedDwells
      .validate(net: durationNeuralNet)
      .share()

    let homeUpdates = homeWorkNeuralNet.state.asObservable()
      .updateHome(labels: labelsSketch)
      .share()

    let workUpdates = homeWorkNeuralNet.state.asObservable()
      .updateWork(labels: labelsSketch)
      .share()

//    let labelUpdates = Observable.of(homeUpdates, workUpdates)
//      .merge()
//      .share()
//
//    let labelsSketchUpdates = Observable.of(labelMerges, labelRemovals, labelUpdates)
//      .merge()
//      .share()

    // Merges are tracked from GPS and Wifi location merges
//    let homeCycleMerges = genericMerges
//      .syncMerges(to: homeCyclesSketch)
//      .share()
//    let workCycleMerges = genericMerges
//      .syncMerges(to: workCyclesSketch)
//      .share()

    // Removals are at the individual cluster ID level
//    let homeCycleRemovals = genericRemovals
//      .syncRemovals(to: homeCyclesSketch)
//      .share()
//    let workCycleRemovals = genericRemovals
//      .syncRemovals(to: workCyclesSketch)
//      .share()

    // Updates the initialAssociation (home) of the Cycles
    let homeCycleHomeUpdates = homeWorkNeuralNet.state.asObservable()
      .updateHome(cycles: homeCyclesSketch)
      .share()
    // TODO: During Eero trial, we never want to overwrite my preset work location
    //    let workCycleWorkUpdates = homeWorkNeuralNet.state.asObservable()
    //      .updateWork(cycles: workCyclesSketch)

    // Additions come from known TripSummaries
    let homeCycleAdditions = genericTrips
      .updateSketch(cycles: homeCyclesSketch, places: placesSketch)
      .share()
    let workCycleAdditions = genericTrips
      .updateSketch(cycles: workCyclesSketch, places: placesSketch)
      .share()

    // Here are all our SketchUpdates
//    let homeCycleUpdates = Observable.of(homeCycleMerges, homeCycleRemovals, homeCycleHomeUpdates, homeCycleAdditions)
//      .merge()
//      .share()
//    // TODO: post-eero we should be syncing /*workCycleWorkUpdates*/
//    let workCycleUpdates = Observable.of(workCycleMerges, workCycleRemovals, workCycleAdditions)
//      .merge()
//      .share()

    // 🍁
    // Captures updates from custom Tracked events
    let customEventsUpdates = customEventsSketch.sketchUpdates.share()

//    let allLeaves = [
//      placesUpdates.map { _ in () },
//      wifiLocationUpdates.map { _ in () },
//      wifiLocationSyncs.map { _ in () },
//      transitionLogsUpdates.map { _ in () },
//      checkOutUpdates.map { _ in () },
//      weekDayUpdates.map { _ in () },
//      checkInUpdates.map { _ in () },
//      dwellTimeUpdates.map { _ in () },
//      occurrencesUpdates.map { _ in () },
//      durationsUpdates.map { _ in () },
//      durationNeuralNetValidations.map { _ in () },
//      labelsSketchUpdates.map { _ in () },
//      homeCycleUpdates.map { _ in () },
//      workCycleUpdates.map { _ in () },
//      customEventsUpdates.map { _ in () }
//    ]

    // 🍁 Subscribe to all leaf Observables 🍁
//    Observable.combineLatest(allLeaves)
//      .subscribe(onNext: { _ in }, onError: { error in
//        print("Got and error \(error.localizedDescription) in the SDK Observable chain. Report to enclosing app?")
//      })
//      .disposed(by: disposeBag)

    if configuration.usePersistence {

      let realm = self.realm.value! // TODO: Remove this

      // Subscribe database writers to the components we are interested in persisting
      //--------------------------------------------------------------------------------------
      let mapper = RealmMapper(realm: realm)

      // Persist user info to local storage
      latestUserInfo.asObservable().subscribe(mapper.writer()).addDisposableTo(disposeBag)

      // Persist wifi visit state to local storage
      configuration.wifiVisitsProvider.arrivalWifiRecord.asObservable()
        .filter { $0 != nil }.map { $0! }
        .subscribe(mapper.writer()).addDisposableTo(disposeBag)
      configuration.wifiVisitsProvider.latestWifiRecord.asObservable()
        .filter { $0 != nil }.map { $0! }
        .subscribe(mapper.writer()).addDisposableTo(disposeBag)
      configuration.wifiVisitsProvider.latestWifiRecord.asObservable()
        .filter { $0 == nil }
        .subscribe(onNext: { _ in
          // Anytime latestWifiRecord goes nil, it will also drop any stored arrival
          try! mapper.realm.write {
            mapper.realm.delete(mapper.realm.objects(RealmWifiRecord.self))
          }
        }).addDisposableTo(disposeBag)

      // Persist place updates to local storage
      placesUpdates.subscribe(mapper.writer()).addDisposableTo(disposeBag)

      // Persist wifiLocations
      wifiLocationUpdates.subscribe(mapper.writer()).addDisposableTo(disposeBag)
      wifiLocationSyncs.subscribe(mapper.writer()).addDisposableTo(disposeBag)

      // Persist location state (LocationState.State)
      locationState.currentState.asObservable().subscribe(mapper.writer()).addDisposableTo(disposeBag)
      // Persist location state (LocationState.State)
      wifiLocationState.currentState.asObservable().subscribe(mapper.writer()).addDisposableTo(disposeBag)

      // Persist histogram updates to local storage
      checkInUpdates.subscribe(mapper.writer()).addDisposableTo(disposeBag)
      checkOutUpdates.subscribe(mapper.writer()).addDisposableTo(disposeBag)
      weekDayUpdates.subscribe(mapper.writer()).addDisposableTo(disposeBag)
      dwellTimeUpdates.subscribe(mapper.writer()).addDisposableTo(disposeBag)
      occurrencesUpdates.subscribe(mapper.writer()).addDisposableTo(disposeBag)

      // Persist transitions data
      transitionsUpdates.subscribe(mapper.writer()).addDisposableTo(disposeBag)
      durationsUpdates.subscribe(mapper.writer()).addDisposableTo(disposeBag)

      // Persist net updates to local storage
      durationNeuralNet.layerData.subscribe(mapper.writer()).addDisposableTo(disposeBag)
      durationNeuralNet.optimizerData.subscribe(mapper.writer()).addDisposableTo(disposeBag)
      durationNeuralNet.updates.subscribe(mapper.writer()).addDisposableTo(disposeBag)

      // Persist labels
      labelsSketchUpdates.subscribe(mapper.writer()).addDisposableTo(disposeBag)

      // Persist cycles
      homeCycleUpdates.subscribe(mapper.writer()).addDisposableTo(disposeBag)
      workCycleUpdates.subscribe(mapper.writer()).addDisposableTo(disposeBag)

      // Persist custom events data
      customEventsUpdates.subscribe(mapper.writer()).addDisposableTo(disposeBag)

      // Persist event context states to local storage
      eventContextInterpreter.contextData.subscribe(mapper.writer()).addDisposableTo(disposeBag)

      // Persist context data to local storage
      contextManager.state.collection.subscribe(mapper.writer()).addDisposableTo(disposeBag)
      contextManager.handlerUpdates.subscribe(mapper.writer()).addDisposableTo(disposeBag)
      contextManager.remoteEvents.subscribe(mapper.writer()).addDisposableTo(disposeBag)

      // Subscribe sync writers to the sketches we are interested in persisting
      //--------------------------------------------------------------------------------------
      let syncer = RealmSyncer(realm: realm)

      // Refresh sketches that have a Persistable representation
      syncer.refresh(actionsFor: Cluster.self)
      syncer.refresh(actionsFor: WifiLocation.self)

      // Persist sync actions to local storage
      transitionLogsUpdates.subscribe(syncer.writer()).addDisposableTo(disposeBag)
      placesUpdates.subscribe(syncer.writer()).addDisposableTo(disposeBag)
      wifiLocationUpdates.subscribe(syncer.writer()).addDisposableTo(disposeBag)
      durationNeuralNet.logs.subscribe(syncer.writer()).addDisposableTo(disposeBag)
      homeWorkNeuralNet.logs.subscribe(syncer.writer()).addDisposableTo(disposeBag)
      passThroughInterpreter.logs.subscribe(syncer.writer()).addDisposableTo(disposeBag)
      // TODO: sync labels. Issue #225
      // labelsSketchUpdates.subscribe(syncer.writer()).addDisposableTo(disposeBag)

      // Subscribe upload writers to the streams we are interested in uploading
      // ONLY if we're running production, not replay!
      //--------------------------------------------------------------------------------------
      if configuration.visitsProvider is Visits {
        let persister = StreamPersister(realm: realm)

        // Upload application state provider data (ApplicationStates)
        configuration.applicationStateProvider.updates.subscribe(persister.writer()).addDisposableTo(disposeBag)

        // Upload battery state provider data (BatteryStates)
        configuration.batteryStateProvider.updates.subscribe(persister.writer()).addDisposableTo(disposeBag)

        // Upload visits provider data (Points)
        visitsEvents.toPoints().subscribe(persister.writer()).addDisposableTo(disposeBag)

        // Upload route provider data (Points)
        locationData.subscribe(persister.writer()).addDisposableTo(disposeBag)

        // Upload wifi visits provider data (WifiVisitsEvents)
        wifiVisitEvents.subscribe(persister.writer()).addDisposableTo(disposeBag)

        // Upload activity record provider data (ActivityRecords)
        configuration.activityRecordProvider.updates.observeOn(MainScheduler.instance)
          .subscribe(persister.writer()).addDisposableTo(disposeBag)
      }
    }

    // Feed some internal properties to expose data to the Dashboard app
    //--------------------------------------------------------------------------------------

    // Bind a property representing the enabled status of the VisitsProvider so
    // other SDK components can simply access that state
    configuration.visitsProvider.enabled
      .bind(to: locationEnabled)
      .disposed(by: disposeBag)

    // Make places internally available
    placesUpdates
      .subscribe(onNext: { [weak self] update in
        guard let `self` = self else { return }
        self.places.value = (self.placesSketch.clusters, update)
      })
      .addDisposableTo(disposeBag)

    // Expose latest transition
    transitionsUpdates
      .getLatest(current: latestTransition.value, places: placesSketch)
      .subscribe(onNext: { [weak self] latest in
        self?.latestTransition.value = latest
      })
      .addDisposableTo(disposeBag)

    // Expose ticks for home and work cycles so the Dashboard can refresh their counts
    // TODO: Remove this junk
    homeCycleUpdates
      .subscribe(onNext: { [weak self] _ in
        self?.homeCycleUpdated.value = ()
      })
      .disposed(by: disposeBag)

    workCycleUpdates
      .subscribe(onNext: { [weak self] _ in
        self?.workCycleUpdated.value = ()
      })
      .disposed(by: disposeBag)

//    // Add all Updatable things to updatables
//    //--------------------------------------------------------------------------------------
//    updatables.append(configuration.applicationStateProvider)
//    updatables.append(configuration.batteryStateProvider)
//    updatables.append(configuration.activityRecordProvider)
//    updatables.append(configuration.wifiVisitsProvider)
//    updatables.append(featureManager)
//    updatables.append(homeWorkNeuralNet)
//    updatables.append(durationNeuralNet)
//    updatables.append(passThroughInterpreter)
//    updatables.append(contextManager) // This should always be last

//    // Trigger features and models
//    //--------------------------------------------------------------------------------------
//    let triggers = Observable.merge([
//                                      visitsEvents.map { _ in () },
//                                      locationData.map { _ in () },
//                                      customEventsUpdates.map { _ in () },
//                                      pushReceived.asObservable()
//                                    ])
//      .throttle(SetSDK.triggerMinInterval, scheduler: MainScheduler.instance)
//      .share()
//
//    triggers.bind { [unowned self] _ in
//        self.trigger()
//      }
//      .disposed(by: disposeBag)

    // Handle post-trigger network work
    //--------------------------------------------------------------------------------------

    // Send device token changes to the server
    let deviceTokenUpdates = pendingDeviceToken.asObservable()
    let userNameUpdates = userName.asObservable()
    Observable.combineLatest(triggers, deviceTokenUpdates, userNameUpdates)
      .filter { [weak self] _, token, userName in
        guard let userInfo = self?.latestUserInfo.value else {
          return false
        }
        let newToken = token ?? userInfo.deviceToken
        let newName = userName ?? userInfo.userName
        guard newToken != nil || newName != nil else {
          return false
        }
        return newToken != userInfo.deviceToken || newName != userInfo.userName
      }
      .flatMap { [weak self] _, token, userName -> Observable<(String?, String?)> in
        let updateRequest = self?.apiClient.updateUserInfo(deviceToken: token, userName: userName) ?? Observable.just(())
        return updateRequest.map { (token, userName) }
      }
      .subscribe(onNext: { [weak self] token, userName in
        guard let `self` = self else { return }
        self.latestUserInfo.value = self.latestUserInfo.value.update(deviceToken: token, userName: userName)
      })
      .disposed(by: disposeBag)

    // Add application state listeners
    //--------------------------------------------------------------------------------------
    NotificationCenter.default.addObserver(self,
                                           selector:#selector(applicationDidBecomeActive(_:)),
                                           name:NSNotification.Name.UIApplicationDidBecomeActive,
                                           object: nil)
    NotificationCenter.default.addObserver(self,
                                           selector:#selector(applicationDidEnterBackground(_:)),
                                           name:NSNotification.Name.UIApplicationDidEnterBackground,
                                           object: nil)

    // Start the GPS visits provider
    //--------------------------------------------------------------------------------------
    gpsVisits.start()
  }

  private func buildComponents() {

    // Load last user info
    if let userInfo = realm.value?.object(ofType: RealmUserInfo.self, forPrimaryKey: RealmUserInfo.keyValue) {
      latestUserInfo.value = UserInfo(persisted: userInfo)
    }

    // Load application state provider
    applicationStateProvider = ApplicationStateProvider()

    // Load battery state provider
    batteryStateProvider = BatteryStateProvider()

    // Load wifi record provider
    wifiRecordsProvider = WifiRecordsProvider()

//<<<<<<< HEAD
//    let wifilocations: [WifiLocation] = realm.value?.objects(RealmWifiLocation.self).map { WifiLocation(persisted: $0) } ?? []
//    wifiLocations = WifiLocations(wifiLocations: Set(wifilocations))
//=======
    // Load activity record provider
    let activityRecords: [ActivityRecord] = realm.value?.objects(RealmActivityRecord.self).map {
      ActivityRecord(persisted: $0)
    } ?? []
    activityRecordsProvider = ActivityRecordsProvider(activities: activityRecords)

    // Load gps visits
    gpsVisits = GPSVisits()
    gpsVisits.trigger = trigger

    // Load gps route manager
    gpsRouteManager = GPSRouteManager()
    gpsRouteManager.trigger = trigger
//>>>>>>> wip

    // Load active wifi visits
    if let wifiRecordLatest = realm.value?.object(ofType: RealmWifiRecord.self, forPrimaryKey: "wifi_record_latest"),
       let wifiRecordArrival = realm.value?.object(ofType: RealmWifiRecord.self, forPrimaryKey: "wifi_record_arrival"){
      wifiVisits = WifiVisits(records: (WifiRecord(persisted: wifiRecordLatest), WifiRecord(persisted: wifiRecordArrival)))
    } else {
      wifiVisits = WifiVisits()
    }

    // Create location states
    // TODO: Figure out how to load trip route and activities from CoreData
    let state: GPSLocationState.State = realm.value?.object(ofType: RealmState.self, forPrimaryKey: RealmState.keyValue)
      .flatMap({ GPSLocationState.State(persisted: $0) }) ?? .unknown
    gpsLocationState = GPSLocationState(state: state, routeProvider: gpsRouteManager, activityRecordProvider: activityRecordsProvider, tripRoute: [], tripActivities: [])

    let wifiState: WifiLocationState.WifiState = realm.value?.object(ofType: RealmWifiState.self, forPrimaryKey: RealmWifiState.keyValue)
      .flatMap({
        WifiLocationState.WifiState(persisted: $0)
      }) ?? .unknown
    wifiLocationState = WifiLocationState(state: wifiState)

    // Create sketches

//<<<<<<< HEAD
    // Reload our place labels
    var labels: [Label] = realm.value?.objects(RealmLabel.self).map { Label(persisted: $0) } ?? []

    // Forces the work label for the Eero location
    // we filter by text being there because the assocation (cluster Id) will gracefully change if
    // merges happen in the future, but this should hit the first start, or maybe second if it doesnt
    // get stored through natural merges etc later
    if labels.filter({ $0.text == "eero" }).count < 1 {
      labels.append(Label(text: "eero", association: "_set-internal-work"))
    }
    labelsSketch = Labels(labels: Set(labels))

    var places: [Cluster] = realm.value?.objects(RealmPlace.self).map { Cluster(persisted: $0) } ?? []

    // Adds an anchor for EERO if it never had a chance to store in realm
    let eeroClusterId = labels.filter{ $0.text == "eero" }.map{ $0.association }.first ?? "_set-internal-work"
    if places.filter({$0.id == eeroClusterId}).count == 0 {
      places.append(Cluster(center: [0.0, 0.0], createdAt: now, lastUpdate: now, mass: 1000, id: eeroClusterId))
    }
    placesSketch = Clusters(clusters: Set(places))
//=======
//    let customEventsHistograms: [Histogram] = realm.value?.objects(RealmHistogram.self)
//      .filter("type == %@", Histogram.ContainerType.customevents.rawValue)
//      .map { Histogram(persisted: $0) } ?? []
//    customEventsSketch = CustomEvents(histograms: Set(customEventsHistograms))
//
//    let labels: [Label] = realm.value?.objects(RealmLabel.self).map { Label(persisted: $0) } ?? []
//    labelsSketch = Labels(labels: Set(labels))
//
//    let places: [Cluster] = realm.value?.objects(RealmPlace.self).map { Cluster(persisted: $0) } ?? []
//    placesSketch = Clusters(kmax: 2, clusters: Set(places))
//>>>>>>> wip
    self.places.value = (placesSketch.clusters, SketchUpdate<Cluster>())

    // Reload our cycles, including any knownledge of our initialAssociation (home)
    let home: String? = labels.filter{ $0.text == "home" }.map{ $0.association }.first
    let allCycles: [Cycle] = realm.value?.objects(RealmCycle.self).map { Cycle(persisted: $0) } ?? []
    let homeCycles: [Cycle] = allCycles.filter{ $0.association == "home-cycles-sketch"}
    homeCyclesSketch = Cycles(id: "home-cycles-sketch", initialAssociation: home, cycles: Set(homeCycles))

    // TODO: later, we will want to update with the latest work id,
    // but here we just preset it to the eero office all the time
    // this allows our "work" label to still be generated by the NN, it just wont effect our workCycles for now
//    let work: String? = labels.filter{ $0.text == "work" }.map{ $0.association }.first
    let workCycles: [Cycle] = allCycles.filter{ $0.association == "work-cycles-sketch"}
    workCyclesSketch = Cycles(id: "work-cycles-sketch", initialAssociation: eeroClusterId, cycles: Set(workCycles))

    let transitions: [Transition] = realm.value?.objects(RealmTransition.self).map { Transition(persisted: $0) } ?? []
    transitionsSketch = Transitions(transitions: Set(transitions))
    if let latestTransition = transitionsSketch.transitions.sorted(by: { $0.lastObserved > $1.lastObserved }).first,
      let leftPlace = self.placesSketch.find(byId: latestTransition.leftId),
      let rightPlace = self.placesSketch.find(byId: latestTransition.rightId) {
      self.latestTransition.value = (latestTransition, (leftPlace, rightPlace))
    }

    let occurrenceHistograms: [Histogram] = realm.value?.objects(RealmHistogram.self)
      .filter("type == %@", Histogram.ContainerType.occurrences.rawValue)
      .map { Histogram(persisted: $0) } ?? []
    occurrencesSketch = Occurrences(histograms: Set(occurrenceHistograms), basis: .day)

    let weekdayHistograms: [Histogram] = realm.value?.objects(RealmHistogram.self)
      .filter("type == %@", Histogram.ContainerType.weekdays.rawValue)
      .map { Histogram(persisted: $0) } ?? []
    weekDaySketch = Occurrences(histograms: Set(weekdayHistograms), basis: .weekday)

    let durationHistograms: [Histogram] = realm.value?.objects(RealmHistogram.self)
      .filter("type == %@", Histogram.ContainerType.durations.rawValue)
      .map { Histogram(persisted: $0) } ?? []

    durationsSketch = Durations(histograms: Set(durationHistograms))

    let dwellTimeHistograms: [Histogram] = realm.value?.objects(RealmHistogram.self)
      .filter("type == %@", Histogram.ContainerType.dwelltimes.rawValue)
      .map { Histogram(persisted: $0) } ?? []
    dwellTimesSketch = Durations(histograms: Set(dwellTimeHistograms))

    let checkOutHistograms: [Histogram] = realm.value?.objects(RealmHistogram.self)
      .filter("type == %@", Histogram.ContainerType.checkouts.rawValue)
      .map { Histogram(persisted: $0) } ?? []
    checkOutSketch = Occurrences(histograms: Set(checkOutHistograms), basis: .day)

    let checkInHistograms: [Histogram] = realm.value?.objects(RealmHistogram.self)
      .filter("type == %@", Histogram.ContainerType.checkins.rawValue)
      .map { Histogram(persisted: $0) } ?? []
    checkInSketch = Occurrences(histograms: Set(checkInHistograms), basis: .day)

    transitionLogsSketch = TransitionLogs()

    let wifiLocationsSet: [WifiLocation] = realm.value?.objects(RealmWifiLocation.self).map {
      WifiLocation(persisted: $0)
    } ?? []
    wifiLocations = WifiLocations(wifiLocations: Set(wifiLocationsSet))

    // Create feature state
    featureManager = FeatureManager()

    // Create nets
    durationNeuralNet = DurationFF5BinNeuralNet(realm: realm.value, featureState: featureManager.state)
    homeWorkNeuralNet = HomeWorkFF2BinNeuralNet(featureState: featureManager.state)

    // Create interpreters
    let eventContextData = realm.value?.object(ofType: RealmEventContextData.self, forPrimaryKey: RealmEventContextData.idKey)
      .flatMap { EventContextData(persisted: $0) }
    eventContextInterpreter = EventContextInterpreter(contextData: eventContextData, featureState: featureManager.state)
    passThroughInterpreter = PassThroughInterpreter(featureState: featureManager.state)

    // Create context manager
    let stateCollection = realm.value?.object(ofType: RealmContextStateCollection.self, forPrimaryKey: "context_state")
      .flatMap { ContextStateCollection(persisted: $0) }
    let handlers: [ContextHandler] = realm.value?.objects(RealmContextHandler.self)
      .map { ContextHandler(persisted: $0) } ?? []
    contextManager = ContextManager(stateCollection: stateCollection, handlers: handlers)
  }

  @objc private func applicationDidBecomeActive(_ notification: NSNotification) {
    customEventsSketch.add(event: "app-active", date: now)
  }

  @objc private func applicationDidEnterBackground(_ notification: NSNotification) {
    pushReceived.onNext(())
  }

}
