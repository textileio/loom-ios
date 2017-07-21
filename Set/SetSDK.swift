import Foundation
import RxSwift
import RxCocoa
import RealmSwift
import CoreLocation
import CoreMotion

public struct Configuration {
  public let clientId: String
  public let clientSecret: String
  public let userId: String
  public let shareUserData: Bool
  internal let bundleId: String?
  internal let countryCode: String?
  internal let locationService: LocationService
  internal let visitsProvider: VisitsProvider
  internal let network: Network
  internal let usePersistence: Bool
  internal let inMemoryRealm: Bool
  internal let resetRealm: Bool
  internal var syncToServer: Bool {
    return shareUserData
      && countryCode == "US"
      && (
        locationService is SetLocationService
        || locationService is MockLocationService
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
      locationService: SetLocationService(),
      visitsProvider: Visits(),
      network: Network(),
      usePersistence: true,
      inMemoryRealm: false,
      resetRealm: false
    )
  }
  
  internal init(clientId: String, clientSecret: String, userId: String, shareUserData: Bool = false, bundleId: String?, countryCode: String?, locationService: LocationService = SetLocationService(), visitsProvider: VisitsProvider = Visits(), network: Network, usePersistence: Bool = true, inMemoryRealm: Bool = false, resetRealm: Bool = false) {
    self.clientId = clientId
    self.clientSecret = clientSecret
    self.userId = userId
    self.shareUserData = shareUserData
    self.bundleId = bundleId
    self.countryCode = countryCode
    self.locationService = locationService
    self.visitsProvider = visitsProvider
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

  private static let touchInterval: TimeInterval = 3600.0

  public static let instance: SetSDK = SetSDK()

  internal var configuration: Configuration!
  internal var apiClient: SetAPIClient!

  internal let contextManager = ContextManager()

  internal var locationState: LocationState!
  internal var checkOutIn: SetCheckOutIn!
  internal var placesSketch: Clusters!
  internal var transitionsSketch: Transitions!
  internal var occurrencesSketch: Occurrences!
  internal var weekDaySketch: Occurrences!
  internal var durationsSketch: Durations!
  internal var dwellTimesSketch: Durations!
  internal var checkOutSketch: Occurrences!
  internal var checkInSketch: Occurrences!
  internal var transitionLogsSketch: TransitionLogs!

  internal var featureState: FeatureState!
  internal var durationFF5BinNet: SetNet!
  internal var homeFF1BinNet: SetNet!
  internal var workFF1BinNet: SetNet!

  internal var latestUserInfo: Variable<UserInfo?> = Variable(nil)
  internal var location: Variable<SetPoint?> = Variable(nil)
  internal var places: Variable<(Set<Cluster>, SketchUpdate<Cluster>)?> = Variable(nil)
  internal var latestTransition: Variable<(Transition, (Cluster, Cluster))?> = Variable(nil)
  internal var currentDwellTime: Variable<DurationConstraint?> = Variable(nil)

  internal var realm: Variable<Realm?> = Variable(nil)

  internal var disposeBag = DisposeBag()

  private var syncPoints: SyncPoints!
  private var syncSketches: SyncSketches!

  // Need to hang onto a reference so that the permissions dialog remains on the screen
  private let dummyLocationManager = CLLocationManager()

  private var running = false

  fileprivate init() {}

  internal func getPoints() -> Observable<([SetPoint], RealmChangeset?)> {
    return realm.asObservable()
      .filter { $0 != nil }
      .map { $0! }
      .flatMap { realm in
        Observable.changeset(ofCollection: realm.objects(RealmPoint.self))
      }
      .map { (points, changeset) in
        return (points.map { SetPoint(persisted: $0) }, changeset)
      }
  }

  internal func getCheckOutInData() -> (uncertainState: Observable<(SetTransitionState, Cluster)?>, knownState: Observable<(SetTransitionState, Cluster)?>, stateChanges: Observable<((SetTransitionState, Cluster), (SetTransitionState, Cluster))>) {
    let uncertain = checkOutIn.uncertainState.asObservable()
      .map { [weak self] state -> (SetTransitionState, Cluster)? in
        guard
          let `self` = self,
          let state = state,
          let stateId = state.id,
          let place = self.placesSketch.find(byId: stateId)
          else { return nil }
        return (state, place)
      }

    let known = checkOutIn.lastKnownState.asObservable()
      .map { [weak self] state -> (SetTransitionState, Cluster)? in
        guard
          let `self` = self,
          let state = state,
          let stateId = state.id,
          let place = self.placesSketch.find(byId: stateId)
          else { return nil }
        return (state, place)
      }

    let changes = checkOutIn.stateChanges
      .asObservable()
      .map { beginningState, endState -> ((SetTransitionState, Cluster), (SetTransitionState, Cluster))? in
        guard
          let beginningStateId = beginningState.id,
          let endStateId = endState.id,
          let beginningPlace = self.placesSketch.find(byId: beginningStateId),
          let endPlace = self.placesSketch.find(byId: endStateId)
          else { return nil }
        return ((beginningState, beginningPlace), (endState, endPlace))
      }
      .filter { $0 != nil }
      .map { $0! }

    return (uncertainState: uncertain, knownState: known, stateChanges: changes)
  }

  /// Trigger the promt for the user to allow location data access
  public func promtForLocationAccess() {
    dummyLocationManager.requestAlwaysAuthorization()
  }

  /// Trigger the promt for the user to allow motion data access
  public func promptForMotionAccess() {
    let motionActivityManager = CMMotionActivityManager()
    motionActivityManager.startActivityUpdates(to: OperationQueue.main) { _ in
    }
    motionActivityManager.stopActivityUpdates()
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

    self.configuration = configuration
    self.apiClient = SetAPIClient(configuration: configuration)

    // TODO: Validate user id format?

    do {
      realm.value = try Realm(configuration: configuration.realmConfig)
    } catch {
      completion(.internalError)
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
      }, onError: { error in
        if case NetworkError.statusCode(let response, _) = error, response.statusCode == 401 || response.statusCode == 403 || response.statusCode == 404 {
          completion(.invalidAppToken)
        } else {
          completion(.internalError)
        }
      })
      .addDisposableTo(disposeBag)

    running = true
  }

  /**
   Shutdown the SetSDK

   Example:

       SetSDK.shutDown()
   */
  public func shutDown() {
    configuration?.locationService.stop()
    realm.value = nil
    configuration = nil
    apiClient = nil
    syncPoints = nil
    syncSketches = nil
    featureState = nil
    FeatureGenerator.lastArrival = nil
    FeatureGenerator.lastDeparture = nil
    disposeBag = DisposeBag()
    running = false
  }

  private func startModel(withConfiguration configuration: Configuration) {
    createModelComponents()

    // Wire together all the components via Observalbes
    //---------------------------------------------------------------------------------------

    // This is our shared Observable of raw location data
    let rawLocationData = configuration.locationService.locationData
      .kalmanFilter()
      .share()

    // Maintain the places sketch
//    let placesUpdates = rawLocationData
//      .filterForPlaceness()
//      .updateSketch(places: placesSketch)
//      .share()

    let placesUpdates = configuration.visitsProvider.events
      .updateSketch(places: placesSketch)
      .share()

    // Combine visits arrive/depart with places additions
    let foo = Observable.zip(configuration.visitsProvider.events, placesUpdates) { visitEvent, placeUpdate in
      return (visitEvent, placeUpdate.added.first!)
    }
    .map { [unowned self] event, cluster -> (VisitsEvent, Cluster) in
      if let parentId = cluster.predictedParent, let parent = self.placesSketch.find(byId: parentId) {
        return (event, parent)
      } else {
        return (event, cluster)
      }
    }

    foo.bind(onNext: locationState.update).disposed(by: disposeBag)

    locationState.completedTrip.asObservable()
      .filter { $0 != nil }
      .map { $0! }
      .subscribe(onNext: { summary in
        print(summary)
      })
      .disposed(by: disposeBag)

    // Update CheckOutIn with placeUpdates
    let checkOutInAdditions = placesUpdates
      .syncAdditions(to: checkOutIn)
      .share()
    let checkOutInMerges = placesUpdates
      .syncMerges(to: checkOutIn)
      .share()
    let checkOutInRemovals = placesUpdates
      .syncRemovals(to: checkOutIn)
      .share()
    // 🍁
    let checkOutInUpdates = Observable.of(checkOutInAdditions, checkOutInMerges, checkOutInRemovals)
      .merge()
      .share()

    // 🍁 Trigger departures in CheckOutIn with locations suitable for departures
    let checkOutInDepartureTriggers = rawLocationData
      .filterForDeparture()
      .triggerDeparture(in: checkOutIn)
      .share()

    // Maintain the transition logs sketch
    let transitionLogsAdditions = checkOutIn.stateChanges
      .updateSketch(transitionLogs: transitionLogsSketch)
      .share()
    let transitionLogsMerges = placesUpdates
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
    let checkOutAdditions = checkOutIn.stateChanges
      .beginState()
      .syncOccurrence(to: checkOutSketch, forType: .checkouts, dateSelector: { $0.end })
      .share()
    let checkOutMerges = placesUpdates
      .syncMerges(to: checkOutSketch)
      .share()
    // 🍁
    let checkOutUpdates = Observable.of(checkOutAdditions, checkOutMerges)
      .merge()
      .share()

    // Maintain the weekday sketch
    let weekDayAdditions = checkOutIn.stateChanges
      .endState()
      .syncOccurrence(to: weekDaySketch, forType: .weekdays, dateSelector: { $0.end })
      .share()
    let weekDayMerges = placesUpdates
      .syncMerges(to: weekDaySketch)
      .share()
    // 🍁
    let weekDayUpdates = Observable.of(weekDayAdditions, weekDayMerges)
      .merge()
      .share()

    // Maintain checkins sketch
    let checkInAdditions = checkOutIn.stateChanges
      .endState()
      .syncOccurrence(to: checkInSketch, forType: .checkins, dateSelector: { $0.start })
      .share()
    let checkInMerges = placesUpdates
      .syncMerges(to: checkInSketch)
      .share()
    // 🍁
    let checkInUpdates = Observable.of(checkInAdditions, checkInMerges)
      .merge()
      .share()

    // Maintain dwelltimes sketch
    let dwellTimeAdditions = checkOutIn.departures
      .syncDuration(to: dwellTimesSketch, forType: .dwelltimes)
      .share()
    let dwellTimeMerges = placesUpdates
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
    let transitionsAdditions = checkOutIn.stateChanges
      .updateSketch(transitions: transitionsSketch)
      .share()
    let transitionsMerges = placesUpdates
      .syncMerges(to: transitionsSketch)
      .share()
    let transitionsRemovals = placesUpdates
      .syncRemovals(to: transitionsSketch)
      .share()
    let transitionsUpdates = Observable.of(transitionsAdditions, transitionsMerges, transitionsRemovals)
      .merge()
      .share()

    // Maintain the occurrences sketch
    let occurrencesAdditions = placesUpdates
      .syncAdditions(to: occurrencesSketch, forType: .occurrences)
      .share()
    let occurrencesMerges = placesUpdates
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
    let durationFF5BinNetValidations = checkOutIn.departures
      .validate(net: durationFF5BinNet)
      .share()

    let homeFF1BinNetFeedback = homeFF1BinNet.localLogUpdates
      .reduce(with: AnySetNetReducer<Cluster>(HomeFF1BinNetReducer()))

    let workFF1BinNetFeedback = workFF1BinNet.localLogUpdates
      .reduce(with: AnySetNetReducer<Cluster>(WorkFF1BinNetReducer()))

    // 🍁
    let allPlacesUpdates = Observable.of(placesUpdates, homeFF1BinNetFeedback, workFF1BinNetFeedback)
      .merge()
      .share()

    let allLeaves = [
      checkOutInUpdates.map { _ in () },
      checkOutInDepartureTriggers.map { _ in () },
      transitionLogsUpdates.map { _ in () },
      checkOutUpdates.map { _ in () },
      weekDayUpdates.map { _ in () },
      checkInUpdates.map { _ in () },
      dwellTimeUpdates.map { _ in () },
      occurrencesUpdates.map { _ in () },
      durationsUpdates.map { _ in () },
      durationFF5BinNetValidations.map { _ in () },
      allPlacesUpdates.map { _ in () }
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

      // Persist state to local storage
      latestUserInfo.asObservable().filter { $0 != nil }.map { $0! }.subscribe(mapper.writer()).addDisposableTo(disposeBag)
      allPlacesUpdates.subscribe(mapper.writer()).addDisposableTo(disposeBag)
      checkOutIn.arrivalStatuses.asObservable().subscribe(mapper.writer()).addDisposableTo(disposeBag)
      checkOutIn.lastKnownState.asObservable().filter { $0 != nil }.map { $0! }.subscribe(mapper.writer()).addDisposableTo(disposeBag)
      checkOutIn.uncertainState.asObservable().filter { $0 != nil }.map { $0! }.subscribe(mapper.writer()).addDisposableTo(disposeBag)
      checkOutIn.uncertainState.asObservable().filter { $0 == nil }.subscribe(onNext: { _ in
        try! self.realm.value?.write {
          self.realm.value?.objects(RealmSetTransitionState.self).filter("type == %@", SetTransitionState.StateType.uncertain.rawValue).forEach {
            self.realm.value?.delete($0)
          }
        }
      })
      .addDisposableTo(disposeBag)
      occurrencesUpdates.subscribe(mapper.writer()).addDisposableTo(disposeBag)
      weekDayUpdates.subscribe(mapper.writer()).addDisposableTo(disposeBag)
      checkInUpdates.subscribe(mapper.writer()).addDisposableTo(disposeBag)
      checkOutUpdates.subscribe(mapper.writer()).addDisposableTo(disposeBag)
      dwellTimeUpdates.subscribe(mapper.writer()).addDisposableTo(disposeBag)
      transitionsUpdates.subscribe(mapper.writer()).addDisposableTo(disposeBag)
      durationsUpdates.subscribe(mapper.writer()).addDisposableTo(disposeBag)
      durationFF5BinNet.layerData.subscribe(mapper.writer()).addDisposableTo(disposeBag)
      durationFF5BinNet.optimizerData.subscribe(mapper.writer()).addDisposableTo(disposeBag)
      durationFF5BinNet.localLogUpdates.subscribe(mapper.writer()).addDisposableTo(disposeBag)

      // Write points to Realm for syncing and create SyncPoints to do the syncing to server,
      // only synced remotely if config says to
      //--------------------------------------------------------------------------------------
      rawLocationData
        .subscribe(mapper.writer())
        .addDisposableTo(disposeBag)
      syncPoints = SyncPoints(configuration: configuration)

      // Subscribe sync writers to the sketches we are interested in persisting
      //--------------------------------------------------------------------------------------
      let syncer = RealmSyncer(realm: realm)

      // Refresh sketches that have a Persistable representation
      syncer.refresh(actionsFor: Cluster.self)

      // Persist sync actions to local storage
      transitionLogsUpdates.subscribe(syncer.writer()).addDisposableTo(disposeBag)
      allPlacesUpdates.subscribe(syncer.writer()).addDisposableTo(disposeBag)
      durationFF5BinNet.remoteLogUpdates.subscribe(syncer.writer()).addDisposableTo(disposeBag)
      homeFF1BinNet.remoteLogUpdates.subscribe(syncer.writer()).addDisposableTo(disposeBag)
      workFF1BinNet.remoteLogUpdates.subscribe(syncer.writer()).addDisposableTo(disposeBag)

      // Persist sketches to remote storage, only synced remotely if config says to
      syncSketches = SyncSketches(configuration: configuration)
    }

    // Feed some internal properties to expose data to the Dashboard app
    //--------------------------------------------------------------------------------------

    // Make raw location data internally available
    rawLocationData
      .subscribe(onNext: { [weak self] point in
        self?.location.value = point
      })
      .addDisposableTo(disposeBag)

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

    // Trigger features and models
    //--------------------------------------------------------------------------------------
    rawLocationData
      .subscribe(onNext: { [weak self] _ in
        guard let `self` = self else { return }
        self.featureState.next()

        // Update current dwell time
        self.currentDwellTime.value = self.getDwellTimeDuration()
      })
      .addDisposableTo(disposeBag)

    // Touch user server-side every hour
    //--------------------------------------------------------------------------------------
    rawLocationData
      .filter { [weak self] _ in
        guard let lastSeen = self?.latestUserInfo.value?.lastSeen else { return true }
        return Date().timeIntervalSince(lastSeen) > SetSDK.touchInterval
      }
      .flatMap { [weak self] _ -> Observable<Void> in
        return self?.apiClient.touchUser() ?? Observable.empty()
      }
      .do(onNext: {
        self.latestUserInfo.value = UserInfo(lastSeen: Date())
      })
      .subscribe()
      .addDisposableTo(disposeBag)

    // Start the location service which will feed the whole system
    //--------------------------------------------------------------------------------------
    configuration.locationService.start()
    configuration.visitsProvider.start()

    featureState.onNext { [weak self] state in
      self?.contextManager.processState(state)
    }
  }

  private func createModelComponents() {

    // Load last user info
    if let userInfo = realm.value?.object(ofType: RealmUserInfo.self, forPrimaryKey: RealmUserInfo.keyValue) {
      self.latestUserInfo.value = UserInfo(persisted: userInfo)
    }

    // Create CheckOutIn
    let lastKnownRealmState = realm.value?.object(ofType: RealmSetTransitionState.self,
                                                  forPrimaryKey: SetTransitionState.StateType.known.rawValue)
    var lastKnownState: SetTransitionState? = nil
    if let lastKnownRealmState = lastKnownRealmState {
      lastKnownState = SetTransitionState(persisted: lastKnownRealmState)
    }
    let uncertainRealmState = realm.value?.object(ofType: RealmSetTransitionState.self,
                                                  forPrimaryKey: SetTransitionState.StateType.uncertain.rawValue)
    var uncertainState: SetTransitionState? = nil
    if let uncertainRealmState = uncertainRealmState {
      uncertainState = SetTransitionState(persisted: uncertainRealmState)
    }
    let lastArrivalStatus = realm.value?.object(ofType: RealmSetBooleanStatus.self,
                                                forPrimaryKey: "SetArrivalStatus")?.status ?? false

    checkOutIn = SetCheckOutIn(lastKnownState: lastKnownState, uncertainState: uncertainState, arrivalStatus: lastArrivalStatus)
    locationState = LocationState()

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
    featureState = FeatureState()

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

    let homeFF1BinNetConfig = HomeFF1BinNetConfig()
    let homeFF1BinNetLogs: [SetNetLog] = realm.value?.objects(RealmNetLog.self)
      .filter("name == %@", homeFF1BinNetConfig.name)
      .map { SetNetLog(persisted: $0) } ?? []
    homeFF1BinNet = SetNet(configuration: homeFF1BinNetConfig, logs: homeFF1BinNetLogs)

    let workFF1BinNetConfig = WorkFF1BinNetConfig()
    let workFF1BinNetLogs: [SetNetLog] = realm.value?.objects(RealmNetLog.self)
      .filter("name == %@", workFF1BinNetConfig.name)
      .map { SetNetLog(persisted: $0) } ?? []
    workFF1BinNet = SetNet(configuration: workFF1BinNetConfig, logs: workFF1BinNetLogs)

    // Register nets
    featureState.register(net: durationFF5BinNet)
    featureState.register(net: homeFF1BinNet)
    featureState.register(net: workFF1BinNet)
  }
}
