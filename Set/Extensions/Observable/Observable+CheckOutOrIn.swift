import Foundation
import RxSwift
import Sketches

extension ObservableType where Self.E == SketchUpdate<Place> {
  func updateSketch(checkOuts sketch: Occurrences) ->  Observable<(SketchUpdate<Histogram>, SketchUpdate<Bin>)> {
    var checkOutSketch = sketch
    return self
      .flatMap { placesSketchUpdate -> Observable<(SketchUpdate<Histogram>, SketchUpdate<Bin>)> in
        // Note: A place update will never have more than one merge
        let mergeCheckOutUpdates = placesSketchUpdate.merged.map { merge in
          return checkOutSketch.merge(merge.0.id, withId: merge.1.id)
        }
        return Observable.from(mergeCheckOutUpdates)
      }
      .shareReplay(0)
  }
}

extension ObservableType where Self.E == (SetTransitionState, SetTransitionState) {
  func updateSketch(checkOuts checkOutSketch: Occurrences) ->  Observable<(SketchUpdate<Histogram>, SketchUpdate<Bin>)> {
    return self
      .flatMap { stateChangeUpdate -> Observable<(SketchUpdate<Histogram>, SketchUpdate<Bin>)> in
        let stateChangeTransition: Observable<(SketchUpdate<Histogram>, SketchUpdate<Bin>)>
        if let id = stateChangeUpdate.0.id {
          let input = OccurrencesInput(id: id, date: stateChangeUpdate.0.end, type: .checkouts)
          stateChangeTransition = checkOutSketch.add(input)
        } else {
          stateChangeTransition = Observable.empty()
        }
        return stateChangeTransition
      }
      .shareReplay(0)
  }
}


extension ObservableType where Self.E == SketchUpdate<Place> {
  func updateSketch(checkIns sketch: Occurrences) ->  Observable<(SketchUpdate<Histogram>, SketchUpdate<Bin>)> {
    var checkInSketch = sketch
    return self
      .flatMap { placesSketchUpdate -> Observable<(SketchUpdate<Histogram>, SketchUpdate<Bin>)> in
        // Note: A place update will never have more than one merge
        let mergeCheckOutUpdates = placesSketchUpdate.merged.map { merge in
          return checkInSketch.merge(merge.0.id, withId: merge.1.id)
        }
        return Observable.from(mergeCheckOutUpdates)
      }
      .shareReplay(0)
  }
}

extension ObservableType where Self.E == (SetTransitionState, SetTransitionState) {
  func updateSketch(checkIns checkInSketch: Occurrences) ->  Observable<(SketchUpdate<Histogram>, SketchUpdate<Bin>)> {
    return self
      .flatMap { stateChangeUpdate -> Observable<(SketchUpdate<Histogram>, SketchUpdate<Bin>)> in
        let stateChangeTransition: Observable<(SketchUpdate<Histogram>, SketchUpdate<Bin>)>
        if let id = stateChangeUpdate.1.id {
          let input = OccurrencesInput(id: id, date: stateChangeUpdate.1.start, type: .checkins)
          stateChangeTransition = checkInSketch.add(input)
        } else {
          stateChangeTransition = Observable.empty()
        }
        return stateChangeTransition
      }
      .shareReplay(0)
  }
}

