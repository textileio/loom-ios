import Foundation
import RxSwift
import RxCocoa
import RxRealm
import RealmSwift
import Sketches
import Moya

public struct SetConfiguration {
  public let clientId: String
  public let clientSecret: String
  public let userId: String
  internal let usingPersistence: Bool
  internal let locationService: LocationService
  internal let provider: AuthenticatedProvider
  
  public init(clientId: String, clientSecret: String, userId: String) {
    
    let provider = AuthenticatedProvider(
      endpointClosure: { (target: SetAPI) -> Endpoint<SetAPI> in
        let defaultEndpoint = MoyaProvider.defaultEndpointMapping(for: target)
        let withEncoding = defaultEndpoint.adding(newParameterEncoding: target.parameterEncoding)
        return withEncoding
      },
      plugins: [AuthenticationHeaderPlugin(), NetworkLoggerPlugin(verbose: true)]
    )
    
    self.init(clientId: clientId, clientSecret: clientSecret, userId: userId, usingPersistence: true, locationService: SetLocationService(), provider: provider)
  }
  
  internal init(clientId: String, clientSecret: String, userId: String, usingPersistence: Bool = true, locationService: LocationService = SetLocationService(), provider: AuthenticatedProvider) {
    self.clientId = clientId
    self.clientSecret = clientSecret
    self.userId = userId
    self.usingPersistence = usingPersistence
    self.locationService = locationService
    self.provider = provider
  }
  
  internal func subjectId(forTokenScope tokenScope: SetAPI.TokenScope) -> String? {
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
  
  internal var configuration: SetConfiguration!
  internal var apiClient: SetAPIClient!

  internal var checkOutIn: SetCheckOutIn!

  internal var placesSketch: Places!
  internal var transitionsSketch: Transitions!
  internal var occurrencesSketch: Occurrences!
  internal var weekDaySketch: Occurrences!
  internal var durationsSketch: Durations!
  internal var checkOutSketch: Occurrences!
  internal var checkInSketch: Occurrences!

  private var disposeBag = DisposeBag()
  private var realm: Variable<Realm?> = Variable(nil)
  private var rawLocationPersistor: RawLocationPersistor!
  private var syncPoints: SyncPoints!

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
          let place = (self.placesSketch.places.filter { $0.id == stateId }.first)
          else { return nil }
        return (state, place)
    }
    
    let last = checkOutIn.lastState.asObservable()
    
    let changes = checkOutIn.stateChanges
      .asObservable()
      .map { beginningState, endState -> ((SetTransitionState, Place), (SetTransitionState, Place))? in
        guard
          let beginningPlace = (self.placesSketch.places.filter { $0.id == beginningState.id }.first),
          let endPlace = (self.placesSketch.places.filter { $0.id == endState.id }.first)
          else { return nil }
        return ((beginningState, beginningPlace), (endState, endPlace))
      }
      .filter { $0 != nil }
      .map { $0! }
    
    return (lastKnownState: lastKnown, lastState: last, stateChanges: changes)
  }

  fileprivate func getCurrentKnownPlace() -> Place? {
    guard let currentState = checkOutIn.getCurrent() else {
      return nil
    }
    guard currentState.id == checkOutIn.lastKnownState.value?.id else {
      return nil
    }
    return placesSketch.places.filter { $0.id == checkOutIn.lastKnownState.value?.id }.first
  }
  
  fileprivate func testSync(begin: Date, end: Date) {
    guard let configuration = configuration else { return }
    self.shutDown()
    
    let locationService = SyncedPointsLocationService(apiClient: apiClient, start: begin, stop: end)
    
    let newConfiguration = SetConfiguration(
      clientId: configuration.clientId,
      clientSecret: configuration.clientSecret,
      userId: configuration.userId,
      usingPersistence: false,
      locationService: locationService,
      provider: configuration.provider
    )
    
    launch(withConfiguration: newConfiguration, validatingAppToken: false) { _ in }
    
    self.resetRealm()
    
    locationService.locationData.subscribe(onCompleted: {
      print("DONE")
    })
    .addDisposableTo(disposeBag)
  }
  
  public func launch(withConfiguration configuration: SetConfiguration, completion: @escaping (SetError?) -> ()) {
    launch(withConfiguration: configuration, validatingAppToken: true, completion: completion)
  }

  private func launch(withConfiguration configuration: SetConfiguration, validatingAppToken: Bool = true, completion: @escaping (SetError?) -> ()) {
    
    self.configuration = configuration
    self.apiClient = SetAPIClient(configuration: configuration)
    
    // TODO: Validate user id format?
    
    let clientToken = TokenData.instance.tokenForScope(tokenScope: .client)
    let clientRegistration: Observable<Token>
    if clientToken?.isValidForSubjectId(configuration.clientId) == true {
      clientRegistration = Observable.just(clientToken!)
    } else {
      clientRegistration = apiClient.registerClient()
        .do(onNext: { token in
          TokenData.instance.set(token: token, forScope: .client)
        })
    }
    
    let userToken = TokenData.instance.tokenForScope(tokenScope: .user)
    let userRegistration: Observable<Token>
    if userToken?.isValidForSubjectId(configuration.userId) == true {
      userRegistration = Observable.just(userToken!)
    } else {
      userRegistration = apiClient.registerUser()
        .do(onNext: { token in
          TokenData.instance.set(token: token, forScope: .user)
        })
    }
    
    let serverRegistration = clientRegistration
      .flatMap { _ in
        return userRegistration
      }
      .map { _ in () }
    
    let registration = validatingAppToken ? serverRegistration : Observable.just(())
    
    registration
      .subscribe(onNext: { [weak self] _ in
        do {
          try self?.createRealm(userId: configuration.userId)
        } catch {
          completion(.internalError)
          return
        }
        self?.startModel(withLocationService: configuration.locationService, userId: configuration.userId, usingPersistence: configuration.usingPersistence)
        completion(nil)
      }, onError: { error in
        if case Moya.Error.statusCode(let response) = error, response.statusCode == 401 {
          completion(.invalidAppToken)
        } else {
          completion(.internalError)
        }
      })
      .addDisposableTo(disposeBag)
  }

  fileprivate func shutDown() {
    configuration?.locationService.stop()
    disposeBag = DisposeBag()
  }
  
  private func resetRealm() {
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
    let transitionsUpdates = Observable.of(transitionsAdditions, transitionsMerges).merge()

    // Maintain the occurrences sketch
    let occurrencesUpdates = placesUpdates
      .updateSketch(occurrences: occurrencesSketch)

    // Maintain the durations sketch
    let durationsUpdates = transitionsUpdates
      .updateSketch(durations: durationsSketch)

    if let realm = realm.value, usingPersistence {
      // Subscribe database writers to the components we are interested in persisting
      //--------------------------------------------------------------------------------------
      let mapper = RealmMapper(realm: realm)
      
      // Only write points to Realm for syncing if we're using the real location service
      if locationService is SetLocationService {
        rawLocationData
          .subscribe(mapper.writer())
          .addDisposableTo(disposeBag)
        syncPoints = SyncPoints(realm: realm, apiClient: apiClient)
      }

      placesUpdates.subscribe(mapper.writer()).addDisposableTo(disposeBag)
      checkOutIn.stateChanges.map { $0.1 }.subscribe(mapper.writer()).addDisposableTo(disposeBag)
      occurrencesUpdates.subscribe(mapper.writer()).addDisposableTo(disposeBag)
      weekDayUpdates.subscribe(mapper.writer()).addDisposableTo(disposeBag)
      transitionsUpdates.subscribe(mapper.writer()).addDisposableTo(disposeBag)
      durationsUpdates.subscribe(mapper.writer()).addDisposableTo(disposeBag)
      checkOutUpdates.subscribe(mapper.writer()).addDisposableTo(disposeBag)
      checkInUpdates.subscribe(mapper.writer()).addDisposableTo(disposeBag)
    } else {
      occurrencesUpdates.subscribe {}.addDisposableTo(disposeBag)
      weekDayUpdates.subscribe {}.addDisposableTo(disposeBag)
      durationsUpdates.subscribe {}.addDisposableTo(disposeBag)
      checkInUpdates.subscribe {}.addDisposableTo(disposeBag)
      checkOutUpdates.subscribe {}.addDisposableTo(disposeBag)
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
  }

  private func createModelComponentsFromRealm() {
    let latestRealmSetState = realm.value?.objects(RealmSetTransitionState.self).sorted(byKeyPath: "start", ascending: false).first
    let latestSetState: SetTransitionState
    if let realmSetState = latestRealmSetState {
      latestSetState = SetTransitionState(persisted: realmSetState)
    } else {
      latestSetState = SetTransitionState()
    }
    checkOutIn = SetCheckOutIn(state: latestSetState)

    let places: [Place] = realm.value?.objects(RealmPlace.self).map { Place(persisted: $0) } ?? []
    placesSketch = Places(kmax: 2, places: Set(places))

    let transitions: [Transition] = realm.value?.objects(RealmTransition.self).map { Transition(persisted: $0) } ?? []
    transitionsSketch = Transitions(transitions: Set(transitions))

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

    let checkOutHistograms: [Histogram] = realm.value?.objects(RealmHistogram.self)
      .filter("type == %@", Histogram.ContainerType.checkouts.rawValue)
      .map { Histogram(persisted: $0) } ?? []
    checkOutSketch = Occurrences(histograms: Set(checkOutHistograms), basis: .day)

    let checkInHistograms: [Histogram] = realm.value?.objects(RealmHistogram.self)
      .filter("type == %@", Histogram.ContainerType.checkins.rawValue)
      .map { Histogram(persisted: $0) } ?? []
    checkInSketch = Occurrences(histograms: Set(checkInHistograms), basis: .day)
  }

  private func createRealm(userId: String) throws {
    var config = Realm.Configuration()
    config.fileURL = config.fileURL!.deletingLastPathComponent().appendingPathComponent("\(userId).realm")
    config.deleteRealmIfMigrationNeeded = true
    realm.value = try Realm(configuration: config)
  }
}

// MARK: Static

public extension SetSDK {

  public static let instance: SetSDK = SetSDK()

  fileprivate static var location: Variable<SetPoint?> = Variable(nil)
  fileprivate static var places: Variable<(Set<Place>, SketchUpdate<Place>)?> = Variable(nil)

  public static func shutDown() {
    instance.shutDown()
  }

  public static func getPoints() -> Observable<([SetPoint], RealmChangeset?)> {
    return instance.getPoints()
  }

  public static func getCheckOutInData() -> (lastKnownState: Observable<(SetTransitionState, Place)?>, lastState: Observable<SetTransitionState?>, stateChanges: Observable<((SetTransitionState, Place), (SetTransitionState, Place))>) {
    return instance.getCheckOutInData()
  }

  public static func getCurrentKnownPlace() -> Place? {
    return instance.getCurrentKnownPlace()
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

  // MARK: Internal test helper methods

  internal static func getStateInstance() -> (current: SetTransitionState?, last: SetTransitionState?) {
    let lastKnownState = instance.checkOutIn.getCurrent()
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
  
  public static func testSync(begin: Date, end: Date) {
    return instance.testSync(begin: begin, end: end)
  }

  public static func getPlaces() -> Variable<(Set<Place>, SketchUpdate<Place>)?> {
    return places
  }

  public static func getLocation() -> Variable<SetPoint?> {
    return location
  }

}
