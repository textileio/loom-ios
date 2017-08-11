import Foundation
import RxSwift

extension ObservableType where Self.E == Array<(updated: String, removed: String)> {
  func syncMerges(to transitionsSketch: Transitions) -> Observable<SketchUpdate<Transition>> {
    return self
      .flatMap { placesSketchUpdate -> Observable<SketchUpdate<Transition>> in
        let transitionsMerges = placesSketchUpdate.map { merge -> SketchUpdate<Transition> in
          return transitionsSketch.merge(merge.updated, with: merge.removed)
        }
        return Observable.from(transitionsMerges)
    }
  }
}

extension ObservableType where Self.E == SketchUpdate<Cluster> {
//  func syncMerges(to transitionsSketch: Transitions) -> Observable<SketchUpdate<Transition>> {
//    return self
//      .flatMap { placesSketchUpdate -> Observable<SketchUpdate<Transition>> in
//        let transitionsMerges = placesSketchUpdate.merged.map { merge -> SketchUpdate<Transition> in
//          return transitionsSketch.merge(merge.updated.id, with: merge.removed.id)
//        }
//        return Observable.from(transitionsMerges)
//      }
//  }

  func syncRemovals(to transitionsSketch: Transitions) -> Observable<SketchUpdate<Transition>> {
    return self
      .flatMap { placesSketchUpdate -> Observable<SketchUpdate<Transition>> in
        let transitionsRemovals = placesSketchUpdate.removed.map { remove -> SketchUpdate<Transition> in
          return transitionsSketch.remove(remove.id)
        }
        return Observable.from(transitionsRemovals)
    }
  }
}

extension ObservableType where Self.E == TripSummary {
  func updateSketch(transitions transitionsSketch: Transitions) -> Observable<SketchUpdate<Transition>> {
    return self
      .flatMap { tripSummary -> Observable<SketchUpdate<Transition>> in
        guard let dwellDuration = tripSummary.dwellDuration else { return Observable.empty() }
        let input = TransitionsInput(
          leftId: tripSummary.leftId,
          rightId: tripSummary.rightId,
          value: dwellDuration,
          between: tripSummary.tripDuration,
          created: tripSummary.rightStart
        )
        return transitionsSketch.add(input)
    }
  }
}
