import Foundation
import RxSwift

extension ObservableType where Self.E == SketchUpdate<Place> {
  func updateSketch(transitionLogs transitionLogsSketch: TransitionLogs) -> Observable<SketchUpdate<TransitionLog>> {
    return self
      .flatMap { placesSketchUpdate -> Observable<SketchUpdate<TransitionLog>> in

        let placesTransitionLog = placesSketchUpdate.merged.map { merge -> SketchUpdate<TransitionLog> in
          return transitionLogsSketch.merge(merge.0.id, with: merge.1.id)
        }

        return Observable.from(placesTransitionLog)
      }
      .share()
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
      .share()
  }
}
