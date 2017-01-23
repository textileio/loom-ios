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

  fileprivate func getPoints() -> Results<RealmPoint> {
    return realm.objects(RealmPoint.self)
  }
  
  fileprivate init() {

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
    
    syncPoints = SyncPoints(realm: realm)
    
    // This is our shared Observable of raw location data
    let rawLocationData = locationService.locationData.shareReplay(0)
    
    // Create the module that will save all raw locations to Realm
    rawLocationPersistor = RawLocationPersistor(rawLocationData: rawLocationData, realm: realm)
    
    // Maintain the places sketch
    let placesSketch = Places() // TODO: Init with saved Places
    let placesUpdates = rawLocationData
      .filterForPlaceness()
      .flatMap { location  -> Observable<SketchUpdate<Place>> in
        let placesInput = PlacesInput(
          x: location.coordinate.longitude,
          y: location.coordinate.latitude,
          date: location.timestamp
        )
        return placesSketch.add(placesInput)
      }
      .do(onNext: { [weak self] update in
        self?.mapper.write(update, from: RealmMapper.from)
      })
      .shareReplay(0)
    
    // Maintain check in/out
    let checkInOut = SetCheckInOut() // TODO: Init with last saved SetState
    let checkInOutUpdates = placesUpdates
      .flatMap { placesUpdate -> Observable<(SetState, SetState)> in
        guard let added = placesUpdate.added else { return Observable.empty() }
        let state = SetState()
        state.id = added.predictedParent
        state.start = added.lastUpdate
        state.end = added.lastUpdate
        return checkInOut.add(state)
      }
      .do(onNext: { [weak self] update in
        self?.mapper.write(update.1)
      })

    // Maintain transitions sketch
    let transitions = Transitions()
    let transitionsUpdates = checkInOutUpdates
      .flatMap { stateChange -> Observable<SketchUpdate<Transition>> in
        return transitions.add(TransitionsInput(leftId: stateChange.0.id,
                                                rightId: stateChange.1.id))
      }
      .do(onNext: { [weak self] update in
        self?.mapper.write(update, from: RealmMapper.from)
      })

    // Maintain the occurrences sketch
    var occurrences = Occurrences()
    _ = placesUpdates
      .do(onNext: { [weak self] update in
        if let added = update.added {
          let addOccurrenceUpdates = occurrences.add(OccurrencesInput(id: added.id,
                                                                      date: added.lastUpdate))
          self?.mapper.write(addOccurrenceUpdates.0, from: RealmMapper.from)
          self?.mapper.write(addOccurrenceUpdates.1, from: RealmMapper.from)
        }
        update.merged.forEach { merge in
          let mergeOccurrenceUpdates = occurrences.merge(merge.0.id,
                                                         withId: merge.0.id)
          self?.mapper.write(mergeOccurrenceUpdates.0, from: RealmMapper.from)
          self?.mapper.write(mergeOccurrenceUpdates.1, from: RealmMapper.from)
        }
      })

    // Maintain the durations sketch
    var durations = Durations()
    _ = Observable.zip(transitionsUpdates, checkInOutUpdates) { $0 }
      .do(onNext: { [weak self] update, stateChange in
        if let added = update.added {
          let duration = stateChange.0.end.timeIntervalSince1970
            - stateChange.0.start.timeIntervalSince1970
          let addDurationUpdates = durations.add(DurationsInput(id: added.id,
                                                                duration: duration))
          self?.mapper.write(addDurationUpdates.0, from: RealmMapper.from)
          self?.mapper.write(addDurationUpdates.1, from: RealmMapper.from)
        }
        update.merged.forEach { merge in
          let mergeDurationUpdates = durations.merge(merge.0.id,
                                                     withId: merge.0.id)
          self?.mapper.write(mergeDurationUpdates.0, from: RealmMapper.from)
          self?.mapper.write(mergeDurationUpdates.1, from: RealmMapper.from)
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
}
