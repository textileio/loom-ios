import Foundation
import RxSwift
import Sketches

extension ObservableType where Self.E == SketchUpdate<Place> {
  func updateSketch(transitions transitionsSketch: Transitions) -> Observable<SketchUpdate<Transition>> {
    return self
      .flatMap { placesSketchUpdate -> Observable<SketchUpdate<Transition>> in
        // Note: A place update will never have more than one merge
        let placesTransition: Observable<SketchUpdate<Transition>>
        if let merge = placesSketchUpdate.merged.first {
          placesTransition = transitionsSketch.merge(merge.0.id, with: merge.1.id)
        } else {
          placesTransition = Observable.empty()
        }
        return placesTransition
      }
      .shareReplay(0)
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
      .shareReplay(0)
  }
}
