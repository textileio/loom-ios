import Foundation
import RxSwift
import RealmSwift
import Sketches

public class SetSDK {

  var placesSketch: Places!
  let checkInOut = SetCheckInOut()
  let transitions = Transitions()
  let occurrences = Occurrences()
  let durations = Durations()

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
    return Markov(transitions: transitions,
                  durations: durations).allNext(leftId: checkInOut.currentState.id,
                                                duration: checkInOut.currentState.duration)
  }

  fileprivate func launch(appToken: String, userId: String, locationService: LocationService, persist: Bool, completion: @escaping (Error?) -> ()) {

    var config = Realm.Configuration()
    config.fileURL = config.fileURL!.deletingLastPathComponent().appendingPathComponent("PHONE_REMOVED.realm")
    realm = try! Realm(configuration: config)

    mapper = RealmMapper(realm: realm)
    self.persist = persist

//    let disposable = SetAPIClient.instance.login(withAppToken: appToken)
//      .flatMap { [unowned self] _ in
//        return self.createRealm(forUserId: userId)
//      }
//      .subscribe(onNext: { [weak self] realm in
//        self?.realm = realm
//        self?.mapper = RealmMapper(realm: realm)
//        self?.launchLocation()
//        completion(nil)
//      })
//    _ = disposeBag.insert(disposable)

    self.locationService = locationService

    launchLocation()
    self.locationService.start()
    completion(nil)
  }

  private func launchLocation() {

    // Initialize all the components with state already stored in Realm
    //---------------------------------------------------------------------------------------
    
    // TODO: Coming ASAP!
    
    let places: [Place] = realm.objects(RealmPlace.self).map { Place(persisted: $0) }
    placesSketch = Places(places: Set(places))
    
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
      .updateSketch(transitions: transitions)

    // Maintain the occurrences sketch
    let occurrencesUpdates = placesUpdates
      .updateSketch(occurrences: occurrences)

    // Maintain the durations sketch
    let durationsUpdates = Observable.zip(transitionsUpdates, checkInOutUpdates) { $0 }
      .updateSketch(durations: durations)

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
      _ = occurrencesUpdates.subscribe {
        print("OCCURRENCE", $0)
      }
      _ = durationsUpdates.subscribe {
        print("DURATION", $0)
      }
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

}
