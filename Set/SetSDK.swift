import Foundation
import RxSwift
import RxCocoa
import RxRealm
import RealmSwift
import Sketches
import Moya

public class SetSDK {

  internal var checkOutIn: SetCheckOutIn!
  internal var placesSketch: Places!
  internal var transitionsSketch: Transitions!
  internal var occurrencesSketch: Occurrences!
  internal var weekDaySketch: Occurrences!
  internal var durationsSketch: Durations!
  internal var checkOutSketch: Occurrences!
  internal var checkInSketch: Occurrences!
  internal var transitionLogsSketch: TransitionLogs!

  internal var realm: Variable<Realm?> = Variable(nil)

  private var disposeBag = DisposeBag()
  private var rawLocationPersistor: RawLocationPersistor!
  private var syncPoints: SyncPoints!
  
  private let queue = DispatchQueue(label: "set")
  private lazy var scheduler: SchedulerType = ConcurrentDispatchQueueScheduler(queue: self.queue)
  
  private var errorHandler: ((SetError) -> ())?

  fileprivate init() {}
  
  fileprivate func getPoints() -> Observable<([SetPoint], RealmChangeset?)> {
    return realm.asObservable()
      .filter { $0 != nil }
      .map { $0! }
      .flatMap { realm in
        Observable.changeset(from: realm.objects(RealmPoint.self))
      }
      .map { (points, changeset) in
        return (points.map { SetPoint(persisted: $0) }, changeset)
      }
  }

  fileprivate func getCheckOutInData() -> (lastKnownState: Observable<(SetTransitionState, Place)?>, lastState: Observable<SetTransitionState?>, stateChanges: Observable<((SetTransitionState, Place), (SetTransitionState, Place))>) {
    let uncertainState = checkOutIn.uncertainState.asObservable()
    let lastKnownState = checkOutIn.lastKnownState.asObservable()
    
    let lastKnown = Observable.combineLatest(uncertainState, lastKnownState) { $0 ?? $1 }
      .map { [weak self] state -> (SetTransitionState, Place)? in
        guard
          let `self` = self,
          let state = state,
          let stateId = state.id,
          let place = self.placesSketch.find(byId: stateId)
          else { return nil }
        return (state, place)
    }
    
    let last = checkOutIn.lastState.asObservable()
    
    let changes = checkOutIn.stateChanges
      .asObservable()
      .map { beginningState, endState -> ((SetTransitionState, Place), (SetTransitionState, Place))? in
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
    
    return (lastKnownState: lastKnown, lastState: last, stateChanges: changes)
  }
  
  fileprivate func testSync(begin: Date, end: Date) {
    guard let userId = SetSDK.userId else { return }
    self.shutDown()
    
    let locationService = SyncedPointsLocationService(userId: userId, start: begin, stop: end)
    SetSDK.locationService = locationService
    SetSDK.usingPersistence = false
    
    launch(validatingAppToken: false) { _ in }
    
    self.resetRealm()
    
    locationService.locationData.subscribe(onCompleted: {
      print("DONE")
    })
  }
  
  fileprivate func syncPointsFromServer() -> Observable<Void> {
    return Observable<LocationService>.create { observer -> Disposable in
      guard let userId = SetSDK.userId else {
        observer.onCompleted()
        return Disposables.create()
      }
      let start = Date(timeIntervalSinceNow: -604800)
      let stop = Date()
      
      self.shutDown()
      self.resetRealm()
      let locationService = SyncedPointsLocationService(userId: userId, start: start, stop: stop)
      observer.onNext(locationService)
      observer.onCompleted()
      return Disposables.create()
    }
    .do(onNext: { [weak self] locationService in
      guard let appToken = SetSDK.appToken,
        let userId = SetSDK.userId
        else {
          fatalError("Unititialized SetSDK. Call SetSDK.initialize() before launching!")
        }
      self?.startModel(withLocationService: locationService, userId: userId, usingPersistence: true)
    })
    .flatMap { locationService in
      return locationService.locationData
    }
    .map { _ in return () }
  }

  fileprivate func launch(validatingAppToken: Bool = true, errorHandler: @escaping (SetError) -> ()) {
    
    self.errorHandler = errorHandler
    
    guard let appToken = SetSDK.appToken,
      let userId = SetSDK.userId,
      let usingPersistence = SetSDK.usingPersistence,
      let locationService = SetSDK.locationService
      else {
        errorHandler(SetError.sdkNotInitialized)
        return
      }
    
    createRealm(userId: userId)
    
    startModel(withLocationService: locationService, userId: userId, usingPersistence: usingPersistence)

    guard validatingAppToken == true else { return }

    SetAPIClient.instance.verify(withAppToken: appToken, userId: userId)
      .timeout(10, scheduler: MainScheduler.asyncInstance)
      .subscribe(onNext: { [weak self] _ in

        // Update the stored state of last time the app token was validated
        let appData = self?.getPersistedAppData()
        try! self?.realm.value?.write {
          appData?.lastAppTokenVerification = Date()
        }
      }, onError: { [weak self] error in
        guard let `self` = self else { return }
        // Shut down the SDK if we get an unauthorized from the server.
        // For any other error, only shut it down if more than a week
        // has passed since our last validation.
        let appData = self.getPersistedAppData()
        if case Moya.Error.statusCode(let response) = error, response.statusCode == 401 ||
          appData.lastAppTokenVerification == nil ||
          appData.lastAppTokenVerification?.compare(Date(timeIntervalSinceNow: -604800)) == .orderedAscending {
          self.shutDown()
          self.errorHandler?(SetError.invalidAppToken)
        }
      })
      .addDisposableTo(disposeBag)
  }

  fileprivate func shutDown() {
    if let locationService = SetSDK.locationService {
      locationService.stop()
    }
    disposeBag = DisposeBag()
  }

  fileprivate func reset() {
    shutDown()
    resetRealm()
    launch(errorHandler: errorHandler ?? { _ in })
  }
  
  internal func resetRealm() {
    try! realm.value?.write {
      realm.value?.deleteAll()
    }
  }
  
  private func getPersistedAppData() -> RealmAppData {
    if let existingAppData = realm.value?.objects(RealmAppData.self).first {
      return existingAppData
    } else {
      let newAppData = RealmAppData()
      try! realm.value?.write {
        realm.value?.add(newAppData)
      }
      return newAppData
    }
  }

  private func startModel(withLocationService locationService: LocationService, userId: String, usingPersistence: Bool) {
    if usingPersistence {
      // Initialize all the components with state already stored in Realm
      createModelComponentsFromRealm()
    } else {
      createEmptyModelComponents()
    }

    // Wire together all the components via Observalbes
    //---------------------------------------------------------------------------------------

    // This is our shared Observable of raw location data
    let rawLocationData = locationService.locationData

    // Maintain the places sketch
    let placesUpdates = rawLocationData
      .filterForPlaceness()
      .updateSketch(places: placesSketch)

    // Make places public
    placesUpdates
      .subscribe(onNext: { update in
        SetSDK.places.value = (self.placesSketch.places, update)
      })
      .addDisposableTo(disposeBag)

    // Subscribe CheckOutIn to placeUpdates
    placesUpdates
      .subscribe(checkOutIn.placesObserver)
      .addDisposableTo(disposeBag)

    // Maintain checkouts sketch
    let checkOutAdditions = checkOutIn.stateChanges
      .updateSketch(checkOuts: checkOutSketch)
    let checkOutMerges = placesUpdates
      .updateSketch(checkOuts: checkOutSketch)
    let checkOutUpdates = Observable.of(checkOutAdditions, checkOutMerges).merge()

    // Maintain the weekday sketch
    let weekDayAdditions = checkOutIn.stateChanges
      .updateSketch(weekDays: weekDaySketch)
    let weekDayMerges = placesUpdates
      .updateSketch(weekDays: weekDaySketch)
    let weekDayUpdates = Observable.of(weekDayAdditions, weekDayMerges).merge()

    // Maintain checkins sketch
    let checkInAdditions = checkOutIn.stateChanges
      .updateSketch(checkIns: checkInSketch)
    let checkInMerges = placesUpdates
      .updateSketch(checkIns: checkInSketch)
    let checkInUpdates = Observable.of(checkInAdditions, checkInMerges).merge()

    // Maintain transitions sketch
    let transitionsAdditions = checkOutIn.stateChanges
      .updateSketch(transitions: transitionsSketch)
    let transitionsMerges = placesUpdates
      .updateSketch(transitions: transitionsSketch)
    let transitionsUpdates = Observable.of(transitionsAdditions, transitionsMerges).merge().shareReplay(0)

    // Maintain the occurrences sketch
    let occurrencesUpdates = placesUpdates
      .updateSketch(occurrences: occurrencesSketch)

    // Maintain the durations sketch
    let durationsUpdates = transitionsUpdates
      .updateSketch(durations: durationsSketch)

    // Maintain the transition logs sketch
    let transitionLogsAdditions = checkOutIn.stateChanges
      .updateSketch(transitionLogs: transitionLogsSketch)
    let transitionLogsMerges = placesUpdates
      .updateSketch(transitionLogs: transitionLogsSketch)
    let transitionLogsUpdates = Observable.of(transitionLogsAdditions, transitionLogsMerges).merge()

    if let realm = realm.value, usingPersistence {
      // Subscribe database writers to the components we are interested in persisting
      //--------------------------------------------------------------------------------------
      let mapper = RealmMapper(realm: realm)
      
      // Only write points to Realm for syncing if we're using the real location service
      if locationService is SetLocationService {
        rawLocationData
          .subscribe(mapper.writer())
          .addDisposableTo(disposeBag)
        syncPoints = SyncPoints(realm: realm, userId: userId)
      }

      placesUpdates.subscribe(mapper.writer()).addDisposableTo(disposeBag)
      checkOutIn.lastKnownState.asObservable().filter { $0 != nil }.map { $0! }.subscribe(mapper.writer()).addDisposableTo(disposeBag)
      checkOutIn.uncertainState.asObservable().filter { $0 != nil }.map { $0! }.subscribe(mapper.writer()).addDisposableTo(disposeBag)
      occurrencesUpdates.subscribe(mapper.writer()).addDisposableTo(disposeBag)
      weekDayUpdates.subscribe(mapper.writer()).addDisposableTo(disposeBag)
      transitionsUpdates.subscribe(mapper.writer()).addDisposableTo(disposeBag)
      durationsUpdates.subscribe(mapper.writer()).addDisposableTo(disposeBag)
      checkOutUpdates.subscribe(mapper.writer()).addDisposableTo(disposeBag)
      checkInUpdates.subscribe(mapper.writer()).addDisposableTo(disposeBag)
      transitionLogsUpdates.subscribe(mapper.writer()).addDisposableTo(disposeBag)
    } else {
      occurrencesUpdates.subscribe {}.addDisposableTo(disposeBag)
      weekDayUpdates.subscribe {}.addDisposableTo(disposeBag)
      durationsUpdates.subscribe {}.addDisposableTo(disposeBag)
      checkInUpdates.subscribe {}.addDisposableTo(disposeBag)
      checkOutUpdates.subscribe {}.addDisposableTo(disposeBag)
      transitionLogsUpdates.subscribe {}.addDisposableTo(disposeBag)
    }

    // Make raw location data public
    rawLocationData
      .subscribe(onNext: { point in
        SetSDK.location.value = point
      })
      .addDisposableTo(disposeBag)

    locationService.start()
  }

  private func createEmptyModelComponents() {
    checkOutIn = SetCheckOutIn()
    placesSketch = Places(kmax: 2)
    transitionsSketch = Transitions()
    occurrencesSketch = Occurrences(basis: .day)
    weekDaySketch = Occurrences(basis: .weekday)
    durationsSketch = Durations()
    checkOutSketch = Occurrences(basis: .day)
    checkInSketch = Occurrences(basis: .day)
    transitionLogsSketch = TransitionLogs()
  }

  private func createModelComponentsFromRealm() {
    let lastKnownRealmState = realm.value?.objects(RealmSetTransitionState.self)
      .filter("type == %@", 0)
      .sorted(byKeyPath: "end", ascending: false).first
    var lastKnownState: SetTransitionState? = nil
    if let lastKnownRealmState = lastKnownRealmState {
      lastKnownState = SetTransitionState(persisted: lastKnownRealmState)
    }
    let uncertainRealmState = realm.value?.objects(RealmSetTransitionState.self)
      .filter("type == %@", 2)
      .sorted(byKeyPath: "end", ascending: false).first
    var uncertainState: SetTransitionState? = nil
    if let uncertainRealmState = uncertainRealmState {
      uncertainState = SetTransitionState(persisted: uncertainRealmState)
    }
    checkOutIn = SetCheckOutIn(lastKnownState: lastKnownState, uncertainState: uncertainState)

    let places: [Place] = realm.value?.objects(RealmPlace.self).map { Place(persisted: $0) } ?? []
    placesSketch = Places(kmax: 2, places: Set(places))

    let transitions: [Transition] = realm.value?.objects(RealmTransition.self).map { Transition(persisted: $0) } ?? []
    transitionsSketch = Transitions(transitions: Set(transitions))

    var occurrenceHistograms: [Histogram] = realm.value?.objects(RealmHistogram.self)
      .filter("type == %@", Histogram.ContainerType.occurrences.rawValue)
      .map { Histogram(persisted: $0) } ?? []

    let occKeys = Set(occurrenceHistograms.filter{ $0.association != nil }.map{ $0.association! })
    print("counts", occKeys.count, occurrenceHistograms.count)
    if false {
    if let realm = realm.value {
      // find all the unique Histogram keys, by Association value
      let occKeys = Set(occurrenceHistograms.filter{ $0.association != nil }.map{ $0.association! })
      // if we have less Association ids than we do for Histograms, then we know we have the mix up
      if occKeys.count < occurrenceHistograms.count {
        var cleanedOccurrenceHistograms = [Histogram]()
        for occKey in occKeys {
          // sorted by count, so we move bins to the largest histogram
          let group = occurrenceHistograms.filter { $0.association == occKey }.sorted(by: {$0.count > $1.count})
          if group.count > 0 {
            // Select the one we'll keep
            let primary = group[0]
            for i in 1..<group.count {
              // Go through each of the next ones and merge their data into the primary
              let dropper = group[i]
              // if the dropper has data
              if dropper.count > 0 {
                // sort insert each bin into our primary histogram
                for bin in dropper.bins {
                  if bin.center > 7 { // do our best to filter out the weekday bins
                    bin.parentId = primary.id
                    primary.sortedInsert(bin)
                  }
                }
                primary.addCount(dropper.count)
                // update our kmax if needed
                if primary.kmax < dropper.kmax {
                  primary.kmax = dropper.kmax
                }
                // update our domains
                primary.domainMin = min(primary.domainMin, dropper.domainMin)
                primary.domainMax = max(primary.domainMax, dropper.domainMax)
              }
              // update all the dropped histo bins to have the new id of the parent
              // then drop the dropper
              try! realm.write {
                for bin in realm.objects(RealmBin.self)
                  .filter("parentId == %@", dropper.id) {
                    bin.parentId = primary.id
                }
                realm.delete(
                  realm.objects(RealmHistogram.self)
                    .filter("id == %@", dropper.id)
                )
              }
            }

            let binUpdates = primary.trim()
            try! realm.write {
              binUpdates.added.forEach { view in
                realm.add(view.persistableRepresentation)
              }
              binUpdates.changed.forEach { view in
                realm.add(view.persistableRepresentation, update: true)
              }
              binUpdates.removed.forEach { view in
                let predicate = NSPredicate(format: "id = %@", view.id)
                realm.objects(RealmBin.self).filter(predicate).forEach {
                  realm.delete($0)
                }
              }
            }

            cleanedOccurrenceHistograms.append(primary)
          }
        }
        // update with our cleaned list
        occurrenceHistograms = cleanedOccurrenceHistograms
      }
    }
    }
    occurrencesSketch = Occurrences(histograms: Set(occurrenceHistograms), basis: .day)

    let weekdayHistograms: [Histogram] = realm.value?.objects(RealmHistogram.self)
      .filter("type == %@", Histogram.ContainerType.weekdays.rawValue)
      .map { Histogram(persisted: $0) } ?? []
    weekDaySketch = Occurrences(histograms: Set(weekdayHistograms), basis: .weekday)

    let durationHistograms: [Histogram] = realm.value?.objects(RealmHistogram.self)
      .filter("type == %@", Histogram.ContainerType.durations.rawValue)
      .map { Histogram(persisted: $0) } ?? []
    durationsSketch = Durations(histograms: Set(durationHistograms))

    let checkOutHistograms: [Histogram] = realm.value?.objects(RealmHistogram.self)
      .filter("type == %@", Histogram.ContainerType.checkouts.rawValue)
      .map { Histogram(persisted: $0) } ?? []
    checkOutSketch = Occurrences(histograms: Set(checkOutHistograms), basis: .day)

    let checkInHistograms: [Histogram] = realm.value?.objects(RealmHistogram.self)
      .filter("type == %@", Histogram.ContainerType.checkins.rawValue)
      .map { Histogram(persisted: $0) } ?? []
    checkInSketch = Occurrences(histograms: Set(checkInHistograms), basis: .day)

    let transitionLogs: [TransitionLog] = realm.value?.objects(RealmTransitionLog.self)
      .sorted(by: {$0.leftStart < $1.leftStart})
      .map { TransitionLog(persisted: $0) } ?? []
    transitionLogsSketch = TransitionLogs(logs: transitionLogs)
  }

  private func createRealm(userId: String) {
    var config = Realm.Configuration()
    config.fileURL = config.fileURL!.deletingLastPathComponent().appendingPathComponent("\(userId).realm")
    config.deleteRealmIfMigrationNeeded = true
    
    if let realm = try? Realm(configuration: config) {
      self.realm.value = realm
    } else {
      errorHandler?(.internalError)
    }
  }

}

// MARK: Static

public extension SetSDK {

  internal static let instance: SetSDK = SetSDK()

  public static var appToken: String?
  public static var userId: String?
  fileprivate static var usingPersistence: Bool?
  fileprivate static var locationService: LocationService?
  fileprivate static var location: Variable<SetPoint?> = Variable(nil)
  fileprivate static var places: Variable<(Set<Place>, SketchUpdate<Place>)?> = Variable(nil)

  internal static func initialize(appToken: String, userId: String, usingPersistence: Bool = true, locationService: LocationService = SetLocationService()) {
    self.appToken = appToken
    self.userId = userId
    self.usingPersistence = usingPersistence
    self.locationService = locationService
  }

  public static func initialize(appToken: String, userId: String) {
    self.initialize(appToken: appToken, userId: userId, usingPersistence: true, locationService: SetLocationService())
  }

  public static func launch(errorHandler: @escaping (SetError) -> ()) {
    instance.launch(errorHandler: errorHandler)
  }

  public static func shutDown() {
    instance.shutDown()
  }

  public static func reset() {
    instance.reset()
  }

  public static func getPoints() -> Observable<([SetPoint], RealmChangeset?)> {
    return instance.getPoints()
  }

  public static func getCheckOutInData() -> (lastKnownState: Observable<(SetTransitionState, Place)?>, lastState: Observable<SetTransitionState?>, stateChanges: Observable<((SetTransitionState, Place), (SetTransitionState, Place))>) {
    return instance.getCheckOutInData()
  }

  public static func getNow() -> (state: SetState, timestamp: Date) {
    return instance.getNow()
  }

  public static func getNext(fromState: SetState = getNow().state) -> (state: SetState, timestamp: Date) {
    return instance.getNext(fromState: fromState)
  }

  public static func getNext(withDepth depth: SetNextDepth) -> (states: [SetState], timestamp: Date) {
    return instance.getNext(withDepth: depth)
  }

  public static func getNext(fromState: SetState, withDepth depth: SetNextDepth) -> (states: [SetState], timestamp: Date) {
    return instance.getNext(fromState: fromState, withDepth: depth)
  }

  public static func getAllNext(fromState: SetState = getNow().state) -> (states: [SetState], timestamp: Date) {
    return instance.getAllNext(fromState: fromState)
  }

  public static func getAllNext(withDepth depth: SetNextDepth) -> (states: [[SetState]], timestamp: Date) {
    return instance.getAllNext(withDepth: depth)
  }

  public static func getAllNext(fromState: SetState, withDepth depth: SetNextDepth) -> (states: [[SetState]], timestamp: Date) {
    return instance.getAllNext(fromState: fromState, withDepth: depth)
  }

  public static func getHome() -> SetPlace? {
    return instance.getHome()
  }

  public static func getLatestTrips(withDepth depth: Int = 1) -> [SetTrip] {
    return instance.getLatestTrips(withDepth: depth)
  }

  public static func syncPointsFromServer() -> Observable<Void> {
    return instance.syncPointsFromServer()
  }

  public static func testSync(begin: Date, end: Date) {
    return instance.testSync(begin: begin, end: end)
  }

  public static func getPlaces() -> Variable<(Set<Place>, SketchUpdate<Place>)?> {
    return places
  }

  public static func getLocation() -> Variable<SetPoint?> {
    return location
  }

  // MARK: Internal test helper methods

  internal static func getStateInstance() -> (current: SetTransitionState?, last: SetTransitionState?) {
    let currentStates = instance.checkOutIn.getCurrent()
    let lastKnownState = currentStates.uncertain ?? currentStates.lastKnown
    let lastState = instance.checkOutIn.lastState.value
    return (current: lastKnownState, last: lastState)
  }

  internal static func getStateInstanceFull() -> (uncertain: SetTransitionState?, known: SetTransitionState?, last: SetTransitionState?) {
    let lastKnownState = instance.checkOutIn.lastKnownState.value
    let uncertainState = instance.checkOutIn.uncertainState.value
    let lastState = instance.checkOutIn.lastState.value
    return (uncertain: uncertainState, known: lastKnownState, last: lastState)
  }

  internal static func getDeparture(fromKnownState state: SetTransitionState, withWindow window: TimeInterval) -> SetTimePrediction? {
    return instance.getDeparture(fromKnownState: state, withWindow: window)
  }

  internal static func getNextFromUnknown() -> FromUnknownPrediction? {
    guard let lastKnownState = instance.checkOutIn.lastKnownState.value,
      let lastKnownStateId = lastKnownState.id,
      let lastKnownPlace = instance.placesSketch.find(byId: lastKnownStateId) else {
        return nil
    }
    return instance.nextFromUnknown(leftId: lastKnownPlace.id,
                                                                 time: lastKnownState.end)
  }

  internal static func printTransitionLogs() {
    instance.transitionLogsSketch.printAll()
  }

}
