import Foundation
import RxSwift
import Sketches

extension ObservableType where Self.E == SketchUpdate<Place> {
  func updateCheckInOut(_ checkInOut: SetCheckInOut) -> Observable<(SetState, SetState)> {
    return self
      .flatMap { placesSketchUpdate -> Observable<(SetState, SetState)> in
        guard let added = placesSketchUpdate.added.first else { return Observable.empty() }
        let state = SetState()
        state.id = added.predictedParent
        state.start = added.lastUpdate
        state.end = added.lastUpdate
        return checkInOut.add(state)
      }
      .shareReplay(0)
  }
}
