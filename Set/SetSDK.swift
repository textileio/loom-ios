import Foundation
import RxSwift
import RealmSwift
import Sketches

public class SetSDK {

  let locationService = SetLocationService()

  private let disposeBag = DisposeBag()
  private var realm: Realm!
  private var mapper: RealmMapper!
  private var rawLocationPersistor: RawLocationPersistor!
  private var syncPoints: SyncPoints!

  private var placesSketch: Places!
  private var checkInOut: SetCheckInOut!
  private var transitions: Transitions!
  private var occurrences: Occurrences!
  private var durations: Durations!

  fileprivate init() {}

  fileprivate func getPoints() -> Results<RealmPoint> {
    return realm.objects(RealmPoint.self)
  }

  fileprivate func getAllNext() -> [(String, Double)] {
    return Markov(transitions: transitions,
                  durations: durations).allNext(leftId: checkInOut.currentState.id,
                                                duration: checkInOut.currentState.duration)
  }

  fileprivate func launch(appToken: String, userId: String) {
    SetAPIClient.instance.login(withAppToken: appToken)
      .flatMap { [unowned self] _ in
        return self.createRealm(forUserId: userId)
      }
      .subscribe(onNext: { [weak self] realm in
        self?.realm = realm
        self?.mapper = RealmMapper(realm: realm)
        self?.launchLocation()
      })
      .addDisposableTo(disposeBag)

    locationService.start()
  }

  private func launchLocation() {

    // This is our shared Observable of raw location data
    let rawLocationData = locationService.locationData
    
    // Create the module that will save all raw locations to Realm
    rawLocationPersistor = RawLocationPersistor(rawLocationData: rawLocationData, realm: realm)

    // Maintain the places sketch
    placesSketch = Places() // TODO: Init with saved Places
    let placesUpdates = rawLocationData
      .filterForPlaceness()
      .updateSketch(places: placesSketch)
      .do(onNext: { update in
        self.mapper.write(update, from: RealmMapper.from)
      })

    // Maintain check in/out
    checkInOut = SetCheckInOut() // TODO: Init with last saved SetState
    let checkInOutUpdates = placesUpdates
      .updateCheckInOut(checkInOut)
      .do(onNext: { update in
        self.mapper.write(update.1)
      })

    // Maintain transitions sketch
    transitions = Transitions()
    let transitionsUpdates = Observable.combineLatest(placesUpdates, checkInOutUpdates) { $0 }
      .updateSketch(transitions: transitions)
      .do(onNext: { update in
        self.mapper.write(update, from: RealmMapper.from)
      })

    // Maintain the occurrences sketch
    occurrences = Occurrences()
    _ = placesUpdates
      .updateSketch(occurrences: occurrences)
      //.subscribeForDBWrites

    // Maintain the durations sketch
    durations = Durations()
    _ = Observable.zip(transitionsUpdates, checkInOutUpdates) { $0 }
      .do(onNext: { update, stateChange in
        if let added = update.added.first {
          let addDurationUpdates = self.durations.add(DurationsInput(id: added.id,
                                                                     duration: stateChange.0.duration))
          self.mapper.write(addDurationUpdates.0, from: RealmMapper.from)
          self.mapper.write(addDurationUpdates.1, from: RealmMapper.from)
        }
        update.merged.forEach { merge in
          let mergeDurationUpdates = self.durations.merge(merge.0.id,
                                                          withId: merge.0.id)
          self.mapper.write(mergeDurationUpdates.0, from: RealmMapper.from)
          self.mapper.write(mergeDurationUpdates.1, from: RealmMapper.from)
        }
      })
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

  public static func launch(appToken: String, userId: String, completion: (Error?) -> ()) {
    instance.launch(appToken: appToken, userId: userId)
  }

  public static func getPoints() -> Results<RealmPoint> {
    return instance.getPoints()
  }

  public static func getAllNext() -> [(String, Double)] {
    return instance.getAllNext()
  }

}
