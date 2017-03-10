import Foundation
import RxSwift
import Sketches

extension ObservableType where Self.E == SketchUpdate<Place> {
  func updateSketch(transitionLogs transitionLogsSketch: TransitionLogs) -> Observable<SketchUpdate<TransitionLog>> {
    return self
      .flatMap { placesSketchUpdate -> Observable<SketchUpdate<TransitionLog>> in
        // Note: A place update will never have more than one merge
        let placesTransitionLog: Observable<SketchUpdate<TransitionLog>>
        if let merge = placesSketchUpdate.merged.first {
          placesTransitionLog = transitionLogsSketch.merge(merge.0.id, with: merge.1.id)
        } else {
          placesTransitionLog = Observable.empty()
        }
        return placesTransitionLog
      }
      .shareReplay(0)
  }
}

extension ObservableType where Self.E == (SetTransitionState, SetTransitionState) {
  func updateSketch(transitionLogs transitionLogsSketch: TransitionLogs) -> Observable<SketchUpdate<TransitionLog>> {
    return self
      .flatMap { stateChangeUpdate -> Observable<SketchUpdate<TransitionLog>> in
        let input = TransitionLogsInput(left: stateChangeUpdate.0, right: stateChangeUpdate.1)
        let stateChangeTransitionLog: Observable<SketchUpdate<TransitionLog>> = transitionLogsSketch.add(input)
        return stateChangeTransitionLog
      }
      .shareReplay(0)
  }
}
