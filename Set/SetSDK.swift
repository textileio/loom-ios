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
    let rawLocationData = locationService.locationData.shareReplay(0)
    
    // Create the module that will save all raw locations to Realm
    rawLocationPersistor = RawLocationPersistor(rawLocationData: rawLocationData, realm: realm)

    // Maintain the places sketch
    placesSketch = Places() // TODO: Init with saved Places
    let placesUpdates = rawLocationData
      .filterForPlaceness()
      .flatMap { location  -> Observable<SketchUpdate<Place>> in
        let placesInput = PlacesInput(
          x: location.coordinate.longitude,
          y: location.coordinate.latitude,
          date: location.timestamp
        )
        return self.placesSketch.add(placesInput)
      }
      .do(onNext: { update in
        self.mapper.write(update, from: RealmMapper.from)
      })
      .shareReplay(0)

    // Maintain check in/out
    checkInOut = SetCheckInOut() // TODO: Init with last saved SetState
    let checkInOutUpdates = placesUpdates
      .flatMap { update -> Observable<(SetState, SetState)> in
        guard let added = update.added else { return Observable.empty() }
        let state = SetState()
        state.id = added.predictedParent
        state.start = added.lastUpdate
        state.end = added.lastUpdate
        return self.checkInOut.add(state)
      }
      .do(onNext: { update in
        self.mapper.write(update.1)
      })
      .shareReplay(0)

    // Maintain transitions sketch
    transitions = Transitions()
    let placeTransitionsUpdates = placesUpdates
      .flatMap { update -> Observable<SketchUpdate<Transition>> in
        guard update.merged.count > 0 else { return Observable.empty() }
        // Note: A place update will never have more than one merge
        return self.transitions.merge(update.merged[0].0.id,
                                      with: update.merged[0].1.id)
      }
    let checkInCheckOutTransitionsUpdates = checkInOutUpdates
      .flatMap { stateChange -> Observable<SketchUpdate<Transition>> in
        return self.transitions.add(TransitionsInput(leftId: stateChange.0.id,
                                                     rightId: stateChange.1.id))
      }
    let transitionsUpdates = Observable.of(placeTransitionsUpdates,
                                           checkInCheckOutTransitionsUpdates)
      .merge()
      .do(onNext: { update in
        self.mapper.write(update, from: RealmMapper.from)
      })

    // Maintain the occurrences sketch
    occurrences = Occurrences()
    _ = placesUpdates
      .do(onNext: { update in
        if let added = update.added {
          let addOccurrenceUpdates = self.occurrences.add(OccurrencesInput(id: added.id,
                                                                           date: added.lastUpdate))
          self.mapper.write(addOccurrenceUpdates.0, from: RealmMapper.from)
          self.mapper.write(addOccurrenceUpdates.1, from: RealmMapper.from)
        }
        update.merged.forEach { merge in
          let mergeOccurrenceUpdates = self.occurrences.merge(merge.0.id,
                                                              withId: merge.0.id)
          self.mapper.write(mergeOccurrenceUpdates.0, from: RealmMapper.from)
          self.mapper.write(mergeOccurrenceUpdates.1, from: RealmMapper.from)
        }
      })

    // Maintain the durations sketch
    durations = Durations()
    _ = Observable.zip(transitionsUpdates, checkInOutUpdates) { $0 }
      .do(onNext: { update, stateChange in
        if let added = update.added {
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
