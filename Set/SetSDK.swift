import Foundation
import RxSwift
import RxCocoa
import RealmSwift
import Analytics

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

var now: Date {
  return nowProvider.now
}

public struct Configuration {
  public let clientId: String
  public let clientSecret: String
  public let userId: String
  public let shareUserData: Bool
  internal let bundleId: String?
  internal let countryCode: String?
  internal let visitsProvider: VisitsProvider
  internal let routeProvider: RouteProvider
  internal var activityRecordProvider: ActivityRecordProvider
  internal var wifiVisitsProvider: WifiVisitsProvider
  internal let network: Network
  internal let usePersistence: Bool
  internal let inMemoryRealm: Bool
  internal let resetRealm: Bool
  internal var syncToServer: Bool {
    return shareUserData
      && countryCode == "US"
      && (
        visitsProvider is Visits
        || visitsProvider is VisitsDummyProvider  // TODO: Fix this up, what should it be?
      )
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

  public init(clientId: String, clientSecret: String, userId: String, shareUserData: Bool = false) {
    let bundleId = Bundle.main.bundleIdentifier
    let countryCode = Locale.current.regionCode
    self.init(
      clientId: clientId,
      clientSecret: clientSecret,
      userId: userId,
      shareUserData: shareUserData,
      bundleId: bundleId,
      countryCode: countryCode,
      visitsProvider: Visits(),
      routeProvider: ProductionRouteProvider(),
      activityRecordProvider: ProductionActivityRecordProvider(),
      wifiVisitsProvider: WifiVisits(),
      network: Network(),
      usePersistence: true,
      inMemoryRealm: false,
      resetRealm: false
    )
  }

  internal init(clientId: String, clientSecret: String, userId: String, shareUserData: Bool = false, bundleId: String?, countryCode: String?, visitsProvider: VisitsProvider, routeProvider: RouteProvider , activityRecordProvider: ActivityRecordProvider, wifiVisitsProvider: WifiVisitsProvider, network: Network, usePersistence: Bool = true, inMemoryRealm: Bool = false, resetRealm: Bool = false) {
    self.clientId = clientId
    self.clientSecret = clientSecret
    self.userId = userId
    self.shareUserData = shareUserData
    self.bundleId = bundleId
    self.countryCode = countryCode
    self.visitsProvider = visitsProvider
    self.routeProvider = routeProvider
    self.activityRecordProvider = activityRecordProvider
    self.wifiVisitsProvider = wifiVisitsProvider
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

  private static let triggerMinInterval: TimeInterval = 0.5
  private static let touchInterval: TimeInterval = 3600.0
  internal static let internalEvents: [String] = ["app-active"]

  public static let instance: SetSDK = SetSDK()

  internal var configuration: Configuration!
  internal var apiClient: SetAPIClient!

  internal var locationState: LocationState!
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

  internal var wifiLocations: WifiLocations!
  internal var wifiLocationState: WifiLocationState!

  internal var featureManager: FeatureManager!
  internal var durationFF5BinNet: SetNet!
  internal var homeWorkFF3BinNet: SetNet!

  internal var contextManager: ContextManager!

  internal let pendingDeviceToken: Variable<String?> = Variable(nil)
  internal let latestUserInfo: Variable<UserInfo> = Variable(UserInfo())
  internal let places: Variable<(Set<Cluster>, SketchUpdate<Cluster>)?> = Variable(nil)
  internal let latestTransition: Variable<(Transition, (Cluster, Cluster))?> = Variable(nil)
  internal let currentDwellTime: Variable<DurationPredictionBounds?> = Variable(nil)
  internal let locationEnabled = Variable(false)

  internal var realm: Variable<Realm?> = Variable(nil)

  internal var disposeBag = DisposeBag()

  internal let notifier = Notifier()

  internal lazy private(set) var permissionsManager: PermissionsManager = PermissionsManager(userInfo: self.latestUserInfo)

  internal var reachability: Reachability!

  private var syncPoints: SyncPoints!
  private var syncActivities: SyncActivities!
  private var syncSketches: SyncSketches!
  private var syncWifi: SyncWifi!

  internal var running = false

  internal let pushReceived = PublishSubject<Void>()

  fileprivate var updatables: [Updatable] = []

  fileprivate init() {}

  internal func registeredForPushNotifications(withToken token: String) {
    pendingDeviceToken.value = token
  }

  // This should only be called by SetSDK+Notifications.
  // All other cases should use pushReceived.onNext(()) which is throttled.
  internal func trigger(completionHandler: @escaping () -> Void = { _ in }) {
    SetSDK.trackWithSegment(event: "Triggering SDK")
    guard running else { return }

    self.updatables.forEach { $0.update() }

    // Update current dwell time
    self.currentDwellTime.value = SetSDK.getDwellTimeDuration()

    // Send any pending context events to server
    self.sendContextEvents(completionHandler: completionHandler)
  }

  private var pendingContextEventIds: Set<String> = []
  internal func sendContextEvents(completionHandler: @escaping () -> Void) {
    guard reachability.latestStatus.value?.reachable ?? false,
          let events = realm.value?.objects(RealmContextEvent.self),
          events.count > 0
      else {
      completionHandler()
      return
    }

    let newEvents = Array(events).filter { [weak self] event in
      !(self?.pendingContextEventIds.contains(event.id) ?? true)
    }
    guard newEvents.count > 0 else {
      completionHandler()
      return
    }
    newEvents.map { $0.id }.forEach {
      pendingContextEventIds.insert($0)
    }

    apiClient.uploadContextEvents(events: newEvents).subscribe(onNext: { [weak self] events in
      SetSDK.trackWithSegment(event: "Sent context events")
      let ids = events.map { $0.id }
      let bounds: [RealmBounds] = events.map { $0.bounds }.flatMap { $0 }
      do {
        try self?.realm.value?.safeWrite {
          self?.realm.value?.delete(events)
          self?.realm.value?.delete(bounds)
        }
      } catch {
        //
      }
      self?.pendingContextEventIds.subtract(Set(ids))
      completionHandler()
    }).disposed(by: disposeBag)
  }

  internal func getRecipes(completionHandler: @escaping () -> Void) {
    apiClient.getRecipes().subscribe(onNext: { [weak self] handlers in
      SetSDK.trackWithSegment(event: "Got recipes")
      self?.contextManager.registerRemoteHandlers(handlers: handlers)
      completionHandler()
    }).disposed(by: disposeBag)
  }

  internal func getPoints() -> Observable<([Point], RealmChangeset?)> {
    return realm.asObservable()
      .filter { $0 != nil }
      .map { $0! }
      .flatMap { realm in
        Observable.changeset(ofCollection: realm.objects(RealmPoint.self))
      }
      .map { (points, changeset) in
        return (points.map { Point(persisted: $0) }, changeset)
      }
  }

  /**
   Start the SetSDK

   - parameter configuration: a Configuration settings object
   - parameter completionHandler: startup callback

   Example:

       SetSDK.launch(configuration: configuration, completion: completionHandler)
   */
  public func launch(with configuration: Configuration, completion: @escaping (SetError?) -> Void) {
    guard !running else {
      completion(.sdkAlreadyRunning)
      return
    }

    running = true

    self.configuration = configuration
    self.apiClient = SetAPIClient(configuration: configuration)

    // TODO: Validate user id format?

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
        self?.startModel(withConfiguration: configuration)
        DispatchQueue.main.async {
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
    configuration?.visitsProvider.stop()
    configuration?.routeProvider.stop()
    configuration?.wifiVisitsProvider.stop()
    realm.value = nil
    configuration = nil
    apiClient = nil
    syncPoints = nil
    syncSketches = nil
    syncWifi = nil
    featureManager = nil
    contextManager = nil
    disposeBag = DisposeBag()
    running = false
  }

  private func startModel(withConfiguration configuration: Configuration) {
    createModelComponents()

    // Wire together all the components via Observalbes
    //---------------------------------------------------------------------------------------

    let locationData = configuration.routeProvider.locationData
      .observeOn(MainScheduler.instance)
      .share()

    let visitsEvents = configuration.visitsProvider.events
      .observeOn(MainScheduler.instance)
      .share()

    // 🍁
    let placesUpdates = visitsEvents
      .updateSketch(places: placesSketch)
      .share()

    // Combine visits arrive/depart with places additions, update LocationState
    let visitsAndPlaces = Observable.zip(visitsEvents, placesUpdates) { visitEvent, placeUpdate in
      return (visitEvent, placeUpdate.added.first!)
    }
    .map { [unowned self] event, cluster -> (VisitsEvent, Cluster) in
      if let parentId = cluster.predictedParent, let parent = self.placesSketch.find(byId: parentId) {
        return (event, parent)
      } else {
        return (event, cluster)
      }
    }
    visitsAndPlaces.bind(onNext: locationState.update).disposed(by: disposeBag)

    // Update LocationState with Places merges
    placesUpdates
      .flatMap { Observable.from($0.merged) }
      .bind(onNext: locationState.handleMerge)
      .disposed(by: disposeBag)

    // Update LocationState with Places removals
    placesUpdates
      .flatMap { Observable.from($0.removed) }
      .bind(onNext: locationState.handleRemove)
      .disposed(by: disposeBag)

    // This should run always. Since it will keep updating our WifiLocations with geo when available
    let wifiLocationAdditions = Observable.combineLatest(self.locationState.currentState.asObservable(), configuration.wifiVisitsProvider.latestWifiRecord.asObservable())
      .filter { $0.1 != nil }
      .map { (currentState, wifiRecord) in
        var clusterId: String?
        if case .place(let known, _, _) = currentState {
          clusterId = known.id
        }
        return (wifiRecord!, clusterId)
      }
      .updateSketch(wifiLocations: wifiLocations)
      .share()

    let wifiLocationPairings = configuration.wifiVisitsProvider.detectedPairs.asObservable()
      .filter { $0 != nil }.map { $0! }
      .updatePairs(wifiLocations: wifiLocations)
      .share()

    let wifiLocationMerges = placesUpdates
      .syncMerges(to: wifiLocations)
      .share()

    let wifiLocationRemovals = placesUpdates
      .syncRemovals(to: wifiLocations)
      .share()

    // 🍁
    let wifiLocationUpdates = Observable.of(wifiLocationPairings, wifiLocationAdditions, wifiLocationMerges, wifiLocationRemovals)
      .merge()
      .share()

    // Update wifiLocationState with WifiLocation merges
    wifiLocationUpdates
      .flatMap { Observable.from($0.merged) }
      .bind(onNext: wifiLocationState.handleMerge)
      .disposed(by: disposeBag)

    // Update wifiLocationState with WifiLocation removals
    wifiLocationUpdates
      .flatMap { Observable.from($0.removed) }
      .bind(onNext: wifiLocationState.handleRemove)
      .disposed(by: disposeBag)

    let wifiVisitEvents = configuration.wifiVisitsProvider.wifiVisitEvents.share()
    wifiVisitEvents
      .bind(onNext: { event in
        if let wifiLocation = self.wifiLocations.find(byBSSID: event.bssid) {
          self.wifiLocationState.update(withEvent: event, onWifi: wifiLocation)
        }
      }).disposed(by: disposeBag)

    // Create versions of wifi trips and dwells that don't send any data
    // when the GPS based visits provider is enabled
    let gpsToggledWifiTrips = wifiLocationState.completedTrips
      .withLatestFrom(configuration.visitsProvider.enabled) { $0 }
      .filter { !$0.1 }
      .map { $0.0 }
    let gpsToggledWifiDwells = wifiLocationState.completedDwells
      .withLatestFrom(configuration.visitsProvider.enabled) { $0 }
      .filter { !$0.1 }
      .map { $0.0 }

    let genericTrips = Observable
      .of(
        locationState.completedTrips.map { $0.summary },
        gpsToggledWifiTrips.map { $0.summary }
      )
      .merge()
      .share()

    let genericDwells = Observable
      .of(
        locationState.completedDwells.map { $0.summary },
        gpsToggledWifiDwells.map { $0.summary }
      )
      .merge()
      .share()

    let genericMerges = Observable.of(
      placesUpdates.map { $0.merged.map { (updated: $0.updated.id, removed: $0.removed.id) } },
      wifiLocationUpdates.map { $0.merged.map { (updated: $0.updated.id, removed: $0.removed.id) }}
    ).merge().share()

    let genericRemovals = Observable.of(
      placesUpdates.map { $0.removed.map { $0.id } },
      wifiLocationUpdates.map { $0.removed.map { $0.id } }
      ).merge().share()

    // Merge labels
    let labelMerges = genericMerges
      .syncMerges(to: labelsSketch)
      .share()

    let labelRemovals = genericRemovals
      .syncRemovals(to: labelsSketch)
      .share()

    // Maintain the transition logs sketch
    let transitionLogsAdditions = genericTrips
      .updateSketch(transitionLogs: transitionLogsSketch)
      .share()

    let transitionLogsMerges = genericMerges
      .syncMerges(to: transitionLogsSketch)
      .share()
    let transitionLogsRemovals = placesUpdates
      .syncRemovals(to: transitionLogsSketch)
      .share()
    
    // 🍁
    let transitionLogsUpdates = Observable.of(transitionLogsAdditions, transitionLogsMerges, transitionLogsRemovals)
      .merge()
      .share()

    // Maintain checkouts sketch
    let checkOutAdditions = genericDwells
      .syncOccurrence(to: checkOutSketch, forType: .checkouts)
      .share()
    let checkOutMerges = genericMerges
      .syncMerges(to: checkOutSketch)
      .share()
    // 🍁
    let checkOutUpdates = Observable.of(checkOutAdditions, checkOutMerges)
      .merge()
      .share()

    // Maintain the weekday sketch -- trip summary
    let weekDayAdditions = genericTrips
      .syncOccurrence(to: weekDaySketch, forType: .weekdays)
      .share()
    let weekDayMerges = genericMerges
      .syncMerges(to: weekDaySketch)
      .share()
    // 🍁
    let weekDayUpdates = Observable.of(weekDayAdditions, weekDayMerges)
      .merge()
      .share()

    // Maintain checkins sketch
    let checkInAdditions = genericTrips
      .syncOccurrence(to: checkInSketch, forType: .checkins)
      .share()
    let checkInMerges = genericMerges
      .syncMerges(to: checkInSketch)
      .share()
    // 🍁
    let checkInUpdates = Observable.of(checkInAdditions, checkInMerges)
      .merge()
      .share()

    // Maintain dwelltimes sketch
    let dwellTimeAdditions = genericDwells
      .syncDuration(to: dwellTimesSketch)
      .share()
    let dwellTimeMerges = genericMerges
      .syncMerges(to: dwellTimesSketch)
      .share()
    let dwellTimeRemovals = placesUpdates
      .syncRemovals(to: dwellTimesSketch)
      .share()
    // 🍁
    let dwellTimeUpdates = Observable.of(dwellTimeAdditions, dwellTimeMerges, dwellTimeRemovals)
      .merge()
      .share()

    // Maintain transitions sketch
    let transitionsAdditions = genericTrips
      .updateSketch(transitions: transitionsSketch)
      .share()
    let transitionsMerges = genericMerges
      .syncMerges(to: transitionsSketch)
      .share()
    let transitionsRemovals = placesUpdates
      .syncRemovals(to: transitionsSketch)
      .share()
    let transitionsUpdates = Observable.of(transitionsAdditions, transitionsMerges, transitionsRemovals)
      .merge()
      .share()

    // Maintain the occurrences sketch
    let occurrencesAdditions = genericDwells
      .syncAdditions(to: occurrencesSketch, forType: .occurrences)
      .share()
    let occurrencesMerges = genericMerges
      .syncMerges(to: occurrencesSketch)
      .share()
    let occurrencesRemovals = placesUpdates
      .syncRemovals(to: occurrencesSketch)
      .share()
    // 🍁
    let occurrencesUpdates = Observable.of(occurrencesAdditions, occurrencesMerges, occurrencesRemovals)
      .merge()
      .share()

    // 🍁 Maintain the durations sketch
    let durationsUpdates = transitionsUpdates
      .updateSketch(durations: durationsSketch)
      .share()

    // 🍁 Feed departure into the net as a correction
    let durationFF5BinNetValidations = locationState.completedDwells
      .validate(net: durationFF5BinNet)
      .share()

    let homeWorkFF3BinNetFeedback = homeWorkFF3BinNet.localLogUpdates
      .reduce(with: AnySetNetReducer<Label>(HomeWorkFF3BinNetReducer()))

    // 🍁
    let labelsSketchUpdates = Observable.of(labelMerges, labelRemovals, homeWorkFF3BinNetFeedback)
      .merge()
      .share()

    // 🍁
    // Captures updates from custom Tracked events
    let customEventsUpdates = customEventsSketch.sketchUpdates.share()

    let allLeaves = [
      transitionLogsUpdates.map { _ in () },
      checkOutUpdates.map { _ in () },
      weekDayUpdates.map { _ in () },
      checkInUpdates.map { _ in () },
      dwellTimeUpdates.map { _ in () },
      occurrencesUpdates.map { _ in () },
      durationsUpdates.map { _ in () },
      durationFF5BinNetValidations.map { _ in () },
      customEventsUpdates.map { _ in () },
      placesUpdates.map { _ in () },
      wifiLocationUpdates.map { _ in () },
      labelsSketchUpdates.map { _ in () }
    ]

    // 🍁 Subscribe to all leaf Observables 🍁
    Observable.combineLatest(allLeaves)
      .subscribe(onNext: { _ in }, onError: { error in
        print("Got and error \(error.localizedDescription) in the SDK Observable chain. Report to enclosing app?")
      })
      .disposed(by: disposeBag)

    if configuration.usePersistence {

      let realm = self.realm.value! // TODO: Remove this

      // Subscribe database writers to the components we are interested in persisting
      //--------------------------------------------------------------------------------------
      let mapper = RealmMapper(realm: realm)

      // Persist user info to local storage
      latestUserInfo.asObservable().subscribe(mapper.writer()).addDisposableTo(disposeBag)

      // Persist labels
      labelsSketchUpdates.subscribe(mapper.writer()).addDisposableTo(disposeBag)

      // Persist wifi visit events
      wifiVisitEvents.subscribe(mapper.writer()).addDisposableTo(disposeBag)

      // Persist wifiLocations
      wifiLocationUpdates.subscribe(mapper.writer()).addDisposableTo(disposeBag)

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

      // Persist visits provider data (Points)
      visitsEvents.toPoints().subscribe(mapper.writer()).addDisposableTo(disposeBag)

      // Persist route provider data (Points)
      locationData.subscribe(mapper.writer()).addDisposableTo(disposeBag)

      // Persist activity record provider data (new ActivityRecords)
      configuration.activityRecordProvider.updates.observeOn(MainScheduler.instance).subscribe(mapper.bulkWriter()).addDisposableTo(disposeBag)

      // Persist trip monitor route and activity updates (changed Points, changed ActivityRecords)
      locationState.tripMonitor.routeUpdates.asObservable().subscribe(mapper.writer()).addDisposableTo(disposeBag)
      locationState.tripMonitor.activityUpdates.asObservable().observeOn(MainScheduler.instance).subscribe(mapper.writer()).addDisposableTo(disposeBag)

      // Persist location state (LocationState.State)
      locationState.currentState.asObservable().subscribe(mapper.writer()).addDisposableTo(disposeBag)
      // Persist location state (LocationState.State)
      wifiLocationState.currentState.asObservable().subscribe(mapper.writer()).addDisposableTo(disposeBag)

      // Persist histogram updates to local storage
      customEventsUpdates.subscribe(mapper.writer()).addDisposableTo(disposeBag)
      occurrencesUpdates.subscribe(mapper.writer()).addDisposableTo(disposeBag)
      weekDayUpdates.subscribe(mapper.writer()).addDisposableTo(disposeBag)
      checkInUpdates.subscribe(mapper.writer()).addDisposableTo(disposeBag)
      checkOutUpdates.subscribe(mapper.writer()).addDisposableTo(disposeBag)
      dwellTimeUpdates.subscribe(mapper.writer()).addDisposableTo(disposeBag)
      transitionsUpdates.subscribe(mapper.writer()).addDisposableTo(disposeBag)
      durationsUpdates.subscribe(mapper.writer()).addDisposableTo(disposeBag)

      // Persist feature state updates to local storage
      featureManager.stateCollection.subscribe(mapper.writer()).addDisposableTo(disposeBag)

      // Persist net updates to local storage
      durationFF5BinNet.layerData.subscribe(mapper.writer()).addDisposableTo(disposeBag)
      durationFF5BinNet.optimizerData.subscribe(mapper.writer()).addDisposableTo(disposeBag)
      durationFF5BinNet.localLogUpdates.subscribe(mapper.writer()).addDisposableTo(disposeBag)

      // Persist context data to local storage
      contextManager.stateCollection.subscribe(mapper.writer()).addDisposableTo(disposeBag)
      contextManager.handlerUpdates.subscribe(mapper.writer()).addDisposableTo(disposeBag)
      contextManager.events.subscribe(mapper.writer()).addDisposableTo(disposeBag)

      // Create sync objects to sync raw data to server (only synced remotely if config says to)
      //--------------------------------------------------------------------------------------
      syncPoints = SyncPoints(configuration: configuration)
      syncActivities = SyncActivities(configuration: configuration)

      // Subscribe sync writers to the sketches we are interested in persisting
      //--------------------------------------------------------------------------------------
      let syncer = RealmSyncer(realm: realm)

      // Refresh sketches that have a Persistable representation
      syncer.refresh(actionsFor: Cluster.self)

      // Persist sync actions to local storage
      transitionLogsUpdates.subscribe(syncer.writer()).addDisposableTo(disposeBag)
      placesUpdates.subscribe(syncer.writer()).addDisposableTo(disposeBag)
      wifiLocationUpdates.subscribe(syncer.writer()).addDisposableTo(disposeBag)
      durationFF5BinNet.remoteLogUpdates.subscribe(syncer.writer()).addDisposableTo(disposeBag)
      homeWorkFF3BinNet.remoteLogUpdates.subscribe(syncer.writer()).addDisposableTo(disposeBag)
      // TODO: sync labels. Issue #225
      // labelsSketchUpdates.subscribe(syncer.writer()).addDisposableTo(disposeBag)

      // Persist sketches to remote storage, only synced remotely if config says to
      syncSketches = SyncSketches(configuration: configuration)
      syncWifi = SyncWifi(configuration: configuration)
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

    // Add all Updatable things to updatables
    //--------------------------------------------------------------------------------------
    updatables.append(reachability)
    updatables.append(configuration.activityRecordProvider)
    updatables.append(configuration.wifiVisitsProvider)
    updatables.append(featureManager)
    updatables.append(contextManager)
    if configuration.usePersistence {
      updatables.append(syncPoints)
    }

    // Trigger features and models
    //--------------------------------------------------------------------------------------
    let triggers = Observable.merge([
      visitsEvents.map { _ in () },
      locationData.map { _ in () },
      customEventsUpdates.map { _ in () },
      pushReceived.asObservable()
    ])
    .throttle(SetSDK.triggerMinInterval, scheduler: MainScheduler.instance)
    .share()

    triggers.bind { [unowned self] _ in
      self.trigger()
    }
    .disposed(by: disposeBag)

    // Handle post-trigger network work
    //--------------------------------------------------------------------------------------
    let reachableAndTriggers = triggers
      .withLatestFrom(reachability.status) { $0 }
      .map { _, reachabilityStatus -> Bool in
        guard reachabilityStatus.reachable else { return false }
        return true
      }
      .share()

    // Send device token changes to the server
    Observable.combineLatest(reachableAndTriggers, pendingDeviceToken.asObservable())
      .filter { [weak self] reachable, token in
        guard let token = token,
              token != self?.latestUserInfo.value.deviceToken,
              reachable
          else { return false }
        return true
      }
      .map { _, token in
        return token!
      }
      .flatMap { [weak self] token -> Observable<String> in
        return (self?.apiClient.registerDeviceToken(token) ?? Observable.empty()).map { token }
      }
      .subscribe(onNext: { [unowned self] token in
        self.latestUserInfo.value = self.latestUserInfo.value.update(deviceToken: token)
      })
      .disposed(by: disposeBag)

    // Touch the server-side user every hour
    reachableAndTriggers
      .filter { [weak self] reachable in
        guard reachable else { return false }
        guard let lastSeen = self?.latestUserInfo.value.lastSeen else { return true }
        return now.timeIntervalSince(lastSeen) > SetSDK.touchInterval
      }
      .flatMap { [weak self] _ -> Observable<Void> in
        return self?.apiClient.touchUser() ?? Observable.empty()
      }
      .subscribe(onNext: { [unowned self] _ in
        self.latestUserInfo.value = self.latestUserInfo.value.update(lastSeen: now)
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

    // Start the visits provider
    //--------------------------------------------------------------------------------------
    configuration.visitsProvider.start()
    configuration.wifiVisitsProvider.start()
  }

  private func createModelComponents() {

    // Load last user info
    if let userInfo = realm.value?.object(ofType: RealmUserInfo.self, forPrimaryKey: RealmUserInfo.keyValue) {
      self.latestUserInfo.value = UserInfo(persisted: userInfo)
    }

    // Load ActivityRecordProvider
    let activityRecords: [ActivityRecord] = realm.value?.objects(RealmActivityRecord.self)
      .map { ActivityRecord(persisted: $0) } ?? []
    configuration.activityRecordProvider.activityRecords = activityRecords

    // Load custom events
    let customEventsHistograms: [Histogram] = realm.value?.objects(RealmHistogram.self)
      .filter("type == %@", Histogram.ContainerType.customevents.rawValue)
      .map { Histogram(persisted: $0) } ?? []

    customEventsSketch = CustomEvents(histograms: Set(customEventsHistograms))

    // Reload our place labels
    let labels: [Label] = realm.value?.objects(RealmLabel.self).map { Label(persisted: $0) } ?? []
    labelsSketch = Labels(labels: Set(labels))

    let wifilocations: [WifiLocation] = realm.value?.objects(RealmWifiLocation.self).map { WifiLocation(persisted: $0) } ?? []
    wifiLocations = WifiLocations(wifiLocations: Set(wifilocations))

    // Load active wifi visits
    if let wifiRecordLatest = realm.value?.object(ofType: RealmWifiRecord.self, forPrimaryKey: "wifi_record_latest") {
      configuration.wifiVisitsProvider.latestWifiRecord.value = WifiRecord(persisted: wifiRecordLatest)
      // If a latest doesn't exist neither would an arrival, so nested IFs
      if let wifiRecordArrival = realm.value?.object(ofType: RealmWifiRecord.self, forPrimaryKey: "wifi_record_arrival") {
        configuration.wifiVisitsProvider.arrivalWifiRecord.value = WifiRecord(persisted: wifiRecordArrival)
      }
    }

    // Create location state
    let tripRoute: [Point] = realm.value?.objects(RealmPoint.self)
      .filter("onRoute == %@", true).map { Point(persisted: $0) } ?? []
    let tripActivities: [ActivityRecord] = realm.value?.objects(RealmActivityRecord.self)
      .filter("onRoute == %@", true).map { ActivityRecord(persisted: $0) } ?? []
    let state: LocationState.State = realm.value?.object(ofType: RealmState.self, forPrimaryKey: RealmState.keyValue)
      .flatMap({ LocationState.State(persisted: $0) }) ?? .unknown
    locationState = LocationState(state: state, configuration: configuration, activityRecordProvider: configuration.activityRecordProvider, tripRoute: tripRoute, tripActivities: tripActivities)

    let wifiState: WifiLocationState.WifiState = realm.value?.object(ofType: RealmWifiState.self, forPrimaryKey: RealmWifiState.keyValue)
      .flatMap({ WifiLocationState.WifiState(persisted: $0) }) ?? .unknown
    wifiLocationState = WifiLocationState(state: wifiState)

    // Create sketches
    let places: [Cluster] = realm.value?.objects(RealmPlace.self).map { Cluster(persisted: $0) } ?? []
    placesSketch = Clusters(kmax: 2, clusters: Set(places))
    self.places.value = (placesSketch.clusters, SketchUpdate<Cluster>())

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

    // Create feature state
    let featureCollection = realm.value?.object(ofType: RealmFeatureCollection.self, forPrimaryKey: "feature_state")
      .flatMap { SetFeatureCollection(persisted: $0) }
    featureManager = FeatureManager(featureCollection: featureCollection)

    // Create nets
    let durationFF5BinNetConfig = DurationFF5BinNetConfig()
    let durationFF5BinNetLayerData: [SetLayerData] = realm.value?.objects(RealmLayerData.self)
      .filter("name == %@", durationFF5BinNetConfig.name)
      .map { SetLayerData(persisted: $0) } ?? []
    let durationFF5BinNetOptimizerData: SetOptimizerData? = realm.value?.objects(RealmOptimizerData.self)
      .filter("name == %@", durationFF5BinNetConfig.name)
      .map { SetOptimizerData(persisted: $0) }.first
    let durationFF5BinNetLogs: [SetNetLog] = realm.value?.objects(RealmNetLog.self)
      .filter("name == %@", durationFF5BinNetConfig.name)
      .map { SetNetLog(persisted: $0) } ?? []
    durationFF5BinNet = SetNet(configuration: durationFF5BinNetConfig, layerData: durationFF5BinNetLayerData, optimizerData: durationFF5BinNetOptimizerData, logs: durationFF5BinNetLogs)

    let homeWorkFF3BinNetConfig = HomeWorkFF3BinNetConfig()
    let homeWorkFF3BinNetLogs: [SetNetLog] = realm.value?.objects(RealmNetLog.self)
      .filter("name == %@", homeWorkFF3BinNetConfig.name)
      .map { SetNetLog(persisted: $0) } ?? []
    homeWorkFF3BinNet = SetNet(configuration: homeWorkFF3BinNetConfig, logs: homeWorkFF3BinNetLogs)

    // Register nets
    featureManager.register(net: durationFF5BinNet)
    featureManager.register(net: homeWorkFF3BinNet)

    // Create context manager
    let stateCollection = realm.value?.object(ofType: RealmContextStateCollection.self, forPrimaryKey: "context_state")
      .flatMap { ContextStateCollection(persisted: $0) }
    let handlers: [ContextHandler] = realm.value?.objects(RealmContextHandler.self)
      .map { ContextHandler(persisted: $0) } ?? []
    contextManager = ContextManager(stateCollection: stateCollection, handlers: handlers)

    // Create reachability
    reachability = Reachability()
  }

  @objc private func applicationDidBecomeActive(_ notification: NSNotification) {
    customEventsSketch.add(event: "app-active", date: now)
  }

  @objc private func applicationDidEnterBackground(_ notification: NSNotification) {
    pushReceived.onNext(())
  }

}
