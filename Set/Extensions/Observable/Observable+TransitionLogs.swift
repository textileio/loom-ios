import Foundation
import RxSwift

extension ObservableType where Self.E == Array<(updated: String, removed: String)> {
  func syncMerges(to transitionLogsSketch: TransitionLogs) -> Observable<SketchUpdate<TransitionLog>> {
    return self
      .flatMap { placesSketchUpdate -> Observable<SketchUpdate<TransitionLog>> in
        let placesTransitionLog = placesSketchUpdate.map { merge -> SketchUpdate<TransitionLog> in
          return transitionLogsSketch.merge(merge.updated, with: merge.removed)
        }
        return Observable.from(placesTransitionLog)
    }
  }
}

extension ObservableType where Self.E == SketchUpdate<Cluster> {

//  func syncMerges(to transitionLogsSketch: TransitionLogs) -> Observable<SketchUpdate<TransitionLog>> {
//    return self
//      .flatMap { placesSketchUpdate -> Observable<SketchUpdate<TransitionLog>> in
//        let placesTransitionLog = placesSketchUpdate.merged.map { merge -> SketchUpdate<TransitionLog> in
//          return transitionLogsSketch.merge(merge.updated.id, with: merge.removed.id)
//        }
//        return Observable.from(placesTransitionLog)
//      }
//  }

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

extension ObservableType where Self.E == TripSummary {
  func updateSketch(transitionLogs transitionLogsSketch: TransitionLogs) -> Observable<SketchUpdate<TransitionLog>> {
    return self
      .flatMap { tripSummary -> Observable<SketchUpdate<TransitionLog>> in
        return transitionLogsSketch.add(tripSummary)
    }
  }
}

