import Foundation
import RxSwift

extension ObservableType where Self.E == SketchUpdate<Place> {
  func update(occurrencesSketch: Occurrences) ->  Observable<(SketchUpdate<Histogram>, SketchUpdate<Bin>)> {
    var occurrencesSketch = occurrencesSketch
    return self
      .flatMap { placesSketchUpdate -> Observable<(SketchUpdate<Histogram>, SketchUpdate<Bin>)> in
        let mergeCheckOutUpdates = placesSketchUpdate.merged.map { merge in
          return occurrencesSketch.merge(merge.0.id, withId: merge.1.id)
        }
        return Observable.from(mergeCheckOutUpdates)
      }
      .shareReplay(0)
  }
}

extension ObservableType where Self.E == (SetTransitionState, SetTransitionState) {
  func selectCheckOut() -> Observable<SetTransitionState> {
    return self.map { $0.0 }
  }

  func selectCheckIn() -> Observable<SetTransitionState> {
    return self.map { $0.1 }
  }
}

extension ObservableType where Self.E == SetTransitionState {
  func update(occurrencesSketch: Occurrences, forContainerType type: Histogram.ContainerType) ->  Observable<(SketchUpdate<Histogram>, SketchUpdate<Bin>)> {
    return self
      .flatMap { state -> Observable<(SketchUpdate<Histogram>, SketchUpdate<Bin>)> in
        let stateChangeTransition: Observable<(SketchUpdate<Histogram>, SketchUpdate<Bin>)>
        if let id = state.id {
          let input = OccurrencesInput(id: id, date: state.end, offset: state.offset, type: type)
          stateChangeTransition = occurrencesSketch.add(input)
        } else {
          stateChangeTransition = Observable.empty()
        }
        return stateChangeTransition
      }
      .shareReplay(0)
  }
}
