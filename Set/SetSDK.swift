import Foundation
import RxSwift
import RxCocoa
import RxRealm
import RealmSwift
import Sketches
import Moya
import UserNotifications

public struct SetConfiguration {
  public let clientId: String
  public let clientSecret: String
  public let userId: String
  internal let usingPersistence: Bool
  internal let usingLogging: Bool
  internal let locationService: LocationService
  internal let provider: AuthenticatedProvider

  public init(clientId: String, clientSecret: String, userId: String) {
    
    let provider = AuthenticatedProvider(
      endpointClosure: { (target: SetAPI) -> Endpoint<SetAPI> in
        return MoyaProvider.defaultEndpointMapping(for: target)
      },
      plugins: [AuthenticationHeaderPlugin(), NetworkLoggerPlugin(verbose: true)]
    )
    
    self.init(clientId: clientId, clientSecret: clientSecret, userId: userId, usingPersistence: true, usingLogging: true, locationService: SetLocationService(), provider: provider)
  }
  
  internal init(clientId: String, clientSecret: String, userId: String, usingPersistence: Bool = false, usingLogging: Bool = false, locationService: LocationService = SetLocationService(), provider: AuthenticatedProvider) {
    self.clientId = clientId
    self.clientSecret = clientSecret
    self.userId = userId
    self.usingPersistence = usingPersistence
    self.usingLogging = usingLogging
    self.locationService = locationService
    self.provider = provider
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
  internal var transitionLogsSketch: TransitionLogs!

  internal var realm: Variable<Realm?> = Variable(nil)

  private var disposeBag = DisposeBag()
  private var rawLocationPersistor: RawLocationPersistor!
  private var syncPoints: SyncPoints!
  private var syncTransitionLogs: SyncTransitionLogs!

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
    guard let configuration = configuration else { return }
    self.shutDown()

    let locationService = SyncedPointsLocationService(apiClient: apiClient, start: begin, stop: end)

    let newConfiguration = SetConfiguration(
      clientId: configuration.clientId,
      clientSecret: configuration.clientSecret,
      userId: configuration.userId,
      usingPersistence: false,
      usingLogging: false,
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

    do {
      try createRealm(userId: configuration.userId)
    } catch {
      completion(.internalError)
      return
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

    let registration = validatingAppToken ? serverRegistration : Observable.just(())

    registration
      .subscribe(onNext: { [weak self] _ in
        self?.startModel(withLocationService: configuration.locationService, userId: configuration.userId, usingPersistence: configuration.usingPersistence, usingLogging: configuration.usingLogging)
        DispatchQueue.main.async {
          completion(nil)
        }
      }, onError: { error in
        if case Moya.Error.statusCode(let response) = error, response.statusCode == 401 || response.statusCode == 403 {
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

  internal func resetRealm() {
    try! realm.value?.write {
      realm.value?.deleteAll()
    }
  }

  private func startModel(withLocationService locationService: LocationService, userId: String, usingPersistence: Bool, usingLogging: Bool) {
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

    // Maintain the transition logs sketch
    let transitionLogsAdditions = checkOutIn.stateChanges
      .updateSketch(transitionLogs: transitionLogsSketch)
    let transitionLogsMerges = placesUpdates
      .updateSketch(transitionLogs: transitionLogsSketch)
    let transitionLogsUpdates = Observable.of(transitionLogsAdditions, transitionLogsMerges).merge().shareReplay(0)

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

    // Expose latest transition
    transitionsUpdates
      .getLatest(current: SetSDK.latestTransition.value, places: placesSketch)
      .subscribe(onNext: { latest in
        SetSDK.latestTransition.value = latest
      })
      .addDisposableTo(disposeBag)

    // Maintain the occurrences sketch
    let occurrencesUpdates = placesUpdates
      .updateSketch(occurrences: occurrencesSketch)

    // Maintain the durations sketch
    let durationsUpdates = transitionsUpdates
      .updateSketch(durations: durationsSketch)

    onArrival(to: .any) { newState in
//      print(newState)
      let content = UNMutableNotificationContent()
      let time = abs(newState.start.timeIntervalSinceNow) / 60
      content.body = "Welcome to \(newState.id), \(time) min ago"
//      print(content.body)
      UNUserNotificationCenter.current().add(UNNotificationRequest(identifier: UUID().uuidString,
                                                                   content: content,
                                                                   trigger: nil))
    }

    onDeparture(from: .any) { newState in
//      print(newState)
      let content = UNMutableNotificationContent()
      let time = abs(newState.start.timeIntervalSinceNow) / 60
      content.body = "Say goodbye to \(newState.id), \(time) min ago"
//      print(content.body)
      UNUserNotificationCenter.current().add(UNNotificationRequest(identifier: UUID().uuidString,
                                                                   content: content,
                                                                   trigger: nil))
    }


    onArrival(to: .home) { newState in
      let content = UNMutableNotificationContent()
      let time = abs(newState.start.timeIntervalSinceNow) / 60
      content.body = "Welcome Home! \(time) min ago"
//      print(content.body)
      UNUserNotificationCenter.current().add(UNNotificationRequest(identifier: UUID().uuidString,
                                                                   content: content,
                                                                   trigger: nil))
    }

    onDeparture(from: .home) { newState in
      let content = UNMutableNotificationContent()
      let time = abs(newState.start.timeIntervalSinceNow) / 60
      content.body = "Bye Home! \(time) min ago"
//      print(content.body)
      UNUserNotificationCenter.current().add(UNNotificationRequest(identifier: UUID().uuidString,
                                                                   content: content,
                                                                   trigger: nil))
    }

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

      // Persist state to local storage
      placesUpdates.subscribe(mapper.writer()).addDisposableTo(disposeBag)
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
      transitionsUpdates.subscribe(mapper.writer()).addDisposableTo(disposeBag)
      durationsUpdates.subscribe(mapper.writer()).addDisposableTo(disposeBag)
      checkInUpdates.subscribe(mapper.writer()).addDisposableTo(disposeBag)
      checkOutUpdates.subscribe(mapper.writer()).addDisposableTo(disposeBag)
    } else {

      // Create empty subscribers to drive the system
      occurrencesUpdates.subscribe {}.addDisposableTo(disposeBag)
      weekDayUpdates.subscribe {}.addDisposableTo(disposeBag)
      durationsUpdates.subscribe {}.addDisposableTo(disposeBag)
      checkInUpdates.subscribe {}.addDisposableTo(disposeBag)
      checkOutUpdates.subscribe {}.addDisposableTo(disposeBag)
    }

    if let realm = realm.value, usingLogging {
      // Subscribe sync writers to the logs we are interested in persisting
      //--------------------------------------------------------------------------------------
      let syncer = RealmSyncer(realm: realm)

      // Persist logs to remote storage
      syncTransitionLogs = SyncTransitionLogs(realm: realm, apiClient: apiClient)

      // Persist log sync actions to local storage
      transitionLogsUpdates.subscribe(syncer.writer()).addDisposableTo(disposeBag)
    } else {

      // Create empty subscriber to drive the logs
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
    checkOutIn = SetCheckOutIn(lastKnownState: lastKnownState, uncertainState: uncertainState)

    let places: [Place] = realm.value?.objects(RealmPlace.self).map { Place(persisted: $0) } ?? []
    placesSketch = Places(kmax: 2, places: Set(places))
    SetSDK.places.value = (placesSketch.places, SketchUpdate<Place>())

    let transitions: [Transition] = realm.value?.objects(RealmTransition.self).map { Transition(persisted: $0) } ?? []
    transitionsSketch = Transitions(transitions: Set(transitions))
    if let latestTransition = transitionsSketch.transitions.sorted(by: { $0.lastObserved > $1.lastObserved }).first,
      let leftPlace = self.placesSketch.find(byId: latestTransition.leftId),
      let rightPlace = self.placesSketch.find(byId: latestTransition.rightId) {
      SetSDK.latestTransition.value = (latestTransition, (leftPlace, rightPlace))
    }

    var occurrenceHistograms: [Histogram] = realm.value?.objects(RealmHistogram.self)
      .filter("type == %@", Histogram.ContainerType.occurrences.rawValue)
      .map { Histogram(persisted: $0) } ?? []

    // Temp: Wipe out corrupted histograms
    if let realm = realm.value {
      // Find all the unique Histogram keys, by Association value
      let occKeys = Set(occurrenceHistograms.filter{ $0.association != nil }.map{ $0.association! })
      // If we have less Association ids than we do for Histograms, then we know we have the mix up
      if occKeys.count < occurrenceHistograms.count {
        try! realm.write {
          for id in occurrenceHistograms.map ({ $0.id }) {
            realm.delete (
              realm.objects(RealmBin.self)
                .filter("parentId == %@", id)
            )
          }
          realm.delete (
            realm.objects(RealmHistogram.self)
              .filter("type == %@", Histogram.ContainerType.occurrences.rawValue)
          )
          occurrenceHistograms = [Histogram]()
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

    transitionLogsSketch = TransitionLogs()
  }

  private func createRealm(userId: String) throws {
    var config = Realm.Configuration(
      schemaVersion: 1,
      migrationBlock: { migration, oldSchemaVersion in
        if (oldSchemaVersion < 1) {
          migration.deleteData(forType: RealmSetTransitionState.className())
        }
    })
    config.fileURL = config.fileURL!.deletingLastPathComponent().appendingPathComponent("\(userId).realm")
    realm.value = try Realm(configuration: config)
  }

}

// MARK: Static

public extension SetSDK {

  public static let instance: SetSDK = SetSDK()

  fileprivate static var location: Variable<SetPoint?> = Variable(nil)
  fileprivate static var places: Variable<(Set<Place>, SketchUpdate<Place>)?> = Variable(nil)
  fileprivate static var latestTransition: Variable<(Transition, (Place, Place))?> = Variable(nil)

  public static func shutDown() {
    instance.shutDown()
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

  public static func getNamedPlace(_ placeType: PlaceType = .home) -> SetPlace? {
    return instance.getNamedPlace(placeType)
  }
  
  public static func getPlaces() -> Variable<(Set<Place>, SketchUpdate<Place>)?> {
    return places
  }

  public static func getLocation() -> Variable<SetPoint?> {
    return location
  }

  internal static func getLatestTransition() -> Variable<(Transition, (Place, Place))?> {
    return latestTransition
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

  internal static func getNextFromUnknown() -> MarkovPrediction? {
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

  internal static func printTransitionLogs() {
    instance.transitionLogsSketch.printAll()
  }

}
