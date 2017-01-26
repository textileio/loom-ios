import Foundation
import RxSwift
import RealmSwift
import Sketches

public class SetSDK {

  var placesSketch: Places!
  var checkInOut: SetCheckInOut!
  var transitionsSketch: Transitions!
  var occurrencesSketch: Occurrences!
  var durationsSketch: Durations!

  private let disposeBag = CompositeDisposable()
  private var locationService: LocationService!
  private var persist: Bool!
  private var realm: Realm!
  private var mapper: RealmMapper!
  private var rawLocationPersistor: RawLocationPersistor!
  private var syncPoints: SyncPoints!

  fileprivate init() {}

  fileprivate func getPoints() -> Results<RealmPoint> {
    return realm.objects(RealmPoint.self)
  }

  fileprivate func getAllNext() -> [(String, Double)] {
    return Markov(transitions: transitionsSketch,
                  durations: durationsSketch).allNext(leftId: checkInOut.currentState.id,
                                                duration: checkInOut.currentState.duration)
  }

  fileprivate func getPlaces() -> Places {
    return placesSketch
  }

  fileprivate func launch(appToken: String, userId: String, locationService: LocationService, persist: Bool, completion: @escaping (Error?) -> ()) {
    self.locationService = locationService
    self.persist = persist

    let disposable = SetAPIClient.instance.verify(withAppToken: appToken, userId: userId)
      .flatMap { [unowned self] _ in
        return self.createRealm(forUserId: userId)
      }
      .subscribe(onNext: { [weak self] realm in
        self?.realm = realm
        self?.mapper = RealmMapper(realm: realm)
        self?.launchLocation()
        self?.locationService.start()
        completion(nil)
      })
    _ = disposeBag.insert(disposable)
  }

  private func launchLocation() {

    // Initialize all the components with state already stored in Realm
    //---------------------------------------------------------------------------------------

    // TODO: Coming ASAP!

    let places: [Place] = realm.objects(RealmPlace.self).map { Place(persisted: $0) }
    placesSketch = Places(places: Set(places))

    let latestRealmSetState = realm.objects(RealmSetState.self).sorted(byKeyPath: "start", ascending: false).first
    let latestSetState: SetState
    if let realmSetState = latestRealmSetState {
      latestSetState = SetState(persisted: realmSetState)
    } else {
      latestSetState = SetState()
    }
    checkInOut = SetCheckInOut(state: latestSetState)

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

    // Wire together all the components via Observalbes
    //---------------------------------------------------------------------------------------

    // This is our shared Observable of raw location data
    let rawLocationData = locationService.locationData

    // Maintain the places sketch
    let placesUpdates = rawLocationData
      .filterForPlaceness()
      .updateSketch(places: placesSketch)

    // Maintain check in/out
    let checkInOutUpdates = placesUpdates
      .updateCheckInOut(checkInOut)

    // Maintain transitions sketch
    let transitionsUpdates = Observable.combineLatest(placesUpdates, checkInOutUpdates) { $0 }
      .updateSketch(transitions: transitionsSketch)

    // Maintain the occurrences sketch
    let occurrencesUpdates = placesUpdates
      .updateSketch(occurrences: occurrencesSketch)

    // Maintain the durations sketch
    let durationsUpdates = Observable.zip(transitionsUpdates, checkInOutUpdates) { $0 }
      .updateSketch(durations: durationsSketch)

    // Subscribe database writers to the components we are interested in persisting
    //--------------------------------------------------------------------------------------

    if persist == true {
      let d0 = rawLocationData.subscribe(mapper.writer())
      let d1 = placesUpdates.subscribe(mapper.writer())
      let d2 = checkInOutUpdates.map { $0.1 }.subscribe(mapper.writer())
      let d3 = transitionsUpdates.subscribe(mapper.writer())
      let d4 = occurrencesUpdates.subscribe(mapper.writer())
      let d5 = durationsUpdates.subscribe(mapper.writer())
      _ = disposeBag.insert(d0)
      _ = disposeBag.insert(d1)
      _ = disposeBag.insert(d2)
      _ = disposeBag.insert(d3)
      _ = disposeBag.insert(d4)
      _ = disposeBag.insert(d5)
    } else {
      _ = occurrencesUpdates.subscribe {}
      _ = durationsUpdates.subscribe {}
    }

  }

  private func createRealm(forUserId userId: String) -> Observable<Realm> {
    return Observable.create { observer -> Disposable in
      var config = Realm.Configuration()
      config.fileURL = config.fileURL!.deletingLastPathComponent().appendingPathComponent("\(userId).realm")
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

  fileprivate static let instance: SetSDK = SetSDK()

  public static func launch(appToken: String, userId: String, locationService: LocationService = SetLocationService(), persist: Bool = true, completion: @escaping (Error?) -> ()) {
    instance.launch(appToken: appToken, userId: userId, locationService: locationService, persist: persist, completion: completion)
  }

  public static func getPoints() -> Results<RealmPoint> {
    return instance.getPoints()
  }

  public static func getAllNext() -> [(String, Double)] {
    return instance.getAllNext()
  }

  public static func getPlaces() -> Places {
    return instance.getPlaces()
  }

}
