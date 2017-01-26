import Foundation
import RxSwift
import Sketches

extension ObservableType where Self.E == (SketchUpdate<Place>, (SetState, SetState)) {
  func updateSketch(transitions transitionsSketch: Transitions) -> Observable<SketchUpdate<Transition>> {
    return self
      .flatMap { placesSketchUpdate, stateChangeUpdate -> Observable<SketchUpdate<Transition>> in
        // Note: A place update will never have more than one merge
        let placesTransition: Observable<SketchUpdate<Transition>>
        if let merge = placesSketchUpdate.merged.first {
          placesTransition = transitionsSketch.merge(merge.0.id, with: merge.1.id)
        } else {
          placesTransition = Observable.empty()
        }
        
        let input = TransitionsInput(leftId: stateChangeUpdate.0.id, rightId: stateChangeUpdate.1.id)
        let stateChangeTransition: Observable<SketchUpdate<Transition>> = transitionsSketch.add(input)
        
        return Observable.of(placesTransition, stateChangeTransition).merge()
      }
      .shareReplay(0)
  }
}

