import Foundation
import RxSwift

extension ObservableType where Self.E == SketchUpdate<Cluster> {
  func syncMerges(to transitionLogsSketch: TransitionLogs) -> Observable<SketchUpdate<TransitionLog>> {
    return self
      .flatMap { placesSketchUpdate -> Observable<SketchUpdate<TransitionLog>> in
        let placesTransitionLog = placesSketchUpdate.merged.map { merge -> SketchUpdate<TransitionLog> in
          return transitionLogsSketch.merge(merge.updated.id, with: merge.removed.id)
        }
        return Observable.from(placesTransitionLog)
      }
  }

  func syncRemovals(to transitionLogsSketch: TransitionLogs) -> Observable<SketchUpdate<TransitionLog>> {
    return self
      .flatMap { placesSketchUpdate -> Observable<SketchUpdate<TransitionLog>> in
        let removals = placesSketchUpdate.removed.map { removed -> SketchUpdate<TransitionLog> in
          return transitionLogsSketch.remove(removed.id)
        }
        return Observable.from(removals)
      }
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
  }
}
