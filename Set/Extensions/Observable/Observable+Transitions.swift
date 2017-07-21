import Foundation
import RxSwift

extension ObservableType where Self.E == SketchUpdate<Cluster> {
  func syncMerges(to transitionsSketch: Transitions) -> Observable<SketchUpdate<Transition>> {
    return self
      .flatMap { placesSketchUpdate -> Observable<SketchUpdate<Transition>> in
        let transitionsMerges = placesSketchUpdate.merged.map { merge -> SketchUpdate<Transition> in
          return transitionsSketch.merge(merge.updated.id, with: merge.removed.id)
        }
        return Observable.from(transitionsMerges)
      }
  }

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

extension ObservableType where Self.E == (SetTransitionState, SetTransitionState) {
  func updateSketch(transitions transitionsSketch: Transitions) -> Observable<SketchUpdate<Transition>> {
    return self
      .flatMap { stateChangeUpdate -> Observable<SketchUpdate<Transition>> in
        let stateChangeTransition: Observable<SketchUpdate<Transition>>
        if let leftId = stateChangeUpdate.0.id, let rightId = stateChangeUpdate.1.id {
          let between = stateChangeUpdate.1.start.timeIntervalSince(stateChangeUpdate.0.end)
          let input = TransitionsInput(leftId: leftId, rightId: rightId, value: stateChangeUpdate.0.duration, between: between, created: stateChangeUpdate.1.start)
          stateChangeTransition = transitionsSketch.add(input)
        } else {
          stateChangeTransition = Observable.empty()
        }
        return stateChangeTransition
      }
  }
}
