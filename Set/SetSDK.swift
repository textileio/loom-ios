import Foundation
import RxSwift
import RealmSwift
import Sketches

public class SetSDK {
  
  internal var checkOutIn: SetCheckOutIn!

  internal var placesSketch: Places!
  internal var transitionsSketch: Transitions!
  internal var occurrencesSketch: Occurrences!
  internal var durationsSketch: Durations!

  private let disposeBag = CompositeDisposable()
  private var realm: Realm!
  private var rawLocationPersistor: RawLocationPersistor!
  private var syncPoints: SyncPoints!

  fileprivate init() {}

  fileprivate func getPoints() -> Results<RealmPoint> {
    return realm.objects(RealmPoint.self)
  }

  fileprivate func getAllNext() -> [(String, Double)] {
    guard let currentState = checkOutIn.lastKnownState, let currentStateId = currentState.id else { return [] }
    return Markov(transitions: transitionsSketch, durations: durationsSketch)
      .allNext(leftId: currentStateId, duration: currentState.duration)
  }

  fileprivate func launch(completion: @escaping (Error?) -> ()) {
    guard let appToken = SetSDK.appToken,
      let userId = SetSDK.userId,
      let usingPersistence = SetSDK.usingPersistence,
      let locationService = SetSDK.locationService
      else {
        fatalError("Unititialized SetSDK. Call SetSDK.initialize() before launching!")
      }

    let disposable = SetAPIClient.instance.verify(withAppToken: appToken, userId: userId)
      .flatMap { [unowned self] _ -> Observable<Realm?> in
        if usingPersistence {
          return self.createRealm(forUserId: userId)
        } else {
          return Observable.just(nil)
        }
      }
      .subscribe(onNext: { [weak self] realm in
        self?.realm = realm
        self?.startModel(withLocationService: locationService, userId: userId, andRealm: realm)
        completion(nil)
      })
    _ = disposeBag.insert(disposable)
  }

  fileprivate func shutDown() {
    if let locationService = SetSDK.locationService {
      locationService.stop()
    }
    disposeBag.dispose()
  }

  fileprivate func reset() {
    shutDown()
    if let realm = realm {
      try! FileManager.default.removeItem(at: realm.configuration.fileURL!)
    }
    launch() { _ in

    }
  }

  private func startModel(withLocationService locationService: LocationService, userId: String, andRealm realm: Realm?) {
    if let realm = realm {
      // Initialize all the components with state already stored in Realm
      createModelComponentsFromRealm(realm)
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

    // Subscribe CheckOutIn to placeUpdates
    let checkOutInDisposable = placesUpdates.subscribe(checkOutIn.placesObserver)
    _ = disposeBag.insert(checkOutInDisposable)
    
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


    if let realm = realm {
      // Subscribe database writers to the components we are interested in persisting
      //--------------------------------------------------------------------------------------
      let mapper = RealmMapper(realm: realm)
      let d0 = rawLocationData.subscribe(mapper.writer())
      let d1 = placesUpdates.subscribe(mapper.writer())
      let d2 = checkOutIn.stateChanges.map { $0.1 }.subscribe(mapper.writer())
      let d3 = transitionsUpdates.subscribe(mapper.writer())
      let d4 = occurrencesUpdates.subscribe(mapper.writer())
      let d5 = durationsUpdates.subscribe(mapper.writer())
      _ = disposeBag.insert(d0)
      _ = disposeBag.insert(d1)
      _ = disposeBag.insert(d2)
      _ = disposeBag.insert(d3)
      _ = disposeBag.insert(d4)
      _ = disposeBag.insert(d5)
      
      // Setup database listeners
      syncPoints = SyncPoints(realm: realm, userId: userId)
      
    } else {
      _ = disposeBag.insert(occurrencesUpdates.subscribe {})
      _ = disposeBag.insert(durationsUpdates.subscribe {})
    }

    locationService.start()
  }

  private func createEmptyModelComponents() {
    checkOutIn = SetCheckOutIn()
    placesSketch = Places()
    transitionsSketch = Transitions()
    occurrencesSketch = Occurrences()
    durationsSketch = Durations()
  }

  private func createModelComponentsFromRealm(_ realm: Realm) {
    let latestRealmSetState = realm.objects(RealmSetState.self).sorted(byKeyPath: "start", ascending: false).first
    let latestSetState: SetState
    if let realmSetState = latestRealmSetState {
      latestSetState = SetState(persisted: realmSetState)
    } else {
      latestSetState = SetState()
    }
    checkOutIn = SetCheckOutIn(state: latestSetState)
    
    let places: [Place] = realm.objects(RealmPlace.self).map { Place(persisted: $0) }
    placesSketch = Places(places: Set(places))

    let transitions: [Transition] = realm.objects(RealmTransition.self).map { Transition(persisted: $0) }
    transitionsSketch = Transitions(transitions: Set(transitions))

    let occurrenceHistograms: [Histogram] = realm.objects(RealmHistogram.self)
      .filter("type == %@", Histogram.ContainerType.occurrences.rawValue)
      .map { Histogram(persisted: $0) }
    occurrencesSketch = Occurrences(histograms: Set(occurrenceHistograms))

    let durationHistograms: [Histogram] = realm.objects(RealmHistogram.self)
      .filter("type == %@", Histogram.ContainerType.durations.rawValue)
      .map { Histogram(persisted: $0) }
    durationsSketch = Durations(histograms: Set(durationHistograms))
  }

  private func createRealm(forUserId userId: String) -> Observable<Realm?> {
    return Observable.create { observer -> Disposable in
      var config = Realm.Configuration()
      config.fileURL = config.fileURL!.deletingLastPathComponent().appendingPathComponent("\(userId).realm")
      config.deleteRealmIfMigrationNeeded = true
      do {
        let realm = try Realm(configuration: config)
        observer.onNext(realm)
        observer.onCompleted()
      }
      catch {
        observer.onError(error)
      }
      return Disposables.create()
    }
  }
}

// MARK: Static

public extension SetSDK {

  internal static let instance: SetSDK = SetSDK()

  fileprivate static var appToken: String?
  fileprivate static var userId: String?
  fileprivate static var usingPersistence: Bool?
  fileprivate static var locationService: LocationService?

  internal static func initialize(appToken: String, userId: String, usingPersistence: Bool = true, locationService: LocationService = SetLocationService() ) {
    self.appToken = appToken
    self.userId = userId
    self.usingPersistence = usingPersistence
    self.locationService = locationService
  }

  public static func initialize(appToken: String, userId: String) {
    self.initialize(appToken: appToken, userId: userId, usingPersistence: true, locationService: SetLocationService())
  }

  public static func launch(completion: @escaping (Error?) -> ()) {
    instance.launch(completion: completion)
  }

  public static func shutDown() {
    instance.shutDown()
  }

  public static func reset() {
    instance.reset()
  }

  public static func getPoints() -> Results<RealmPoint> {
    return instance.getPoints()
  }

  public static func getAllNext() -> [(String, Double)] {
    return instance.getAllNext()
  }

}
