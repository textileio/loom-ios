import Foundation
import RxSwift

extension ObservableType where Self.E == (SetTransitionState, SetTransitionState) {
  func updateSketch(checkOuts checkOutSketch: Occurrences) ->  Observable<(SketchUpdate<Histogram>, SketchUpdate<Bin>)> {
    return self
      .flatMap { stateChangeUpdate -> Observable<(SketchUpdate<Histogram>, SketchUpdate<Bin>)> in
        let stateChangeTransition: Observable<(SketchUpdate<Histogram>, SketchUpdate<Bin>)>
        if let id = stateChangeUpdate.0.id {
          let input = OccurrencesInput(id: id, date: stateChangeUpdate.0.end, offset: stateChangeUpdate.0.offset, type: .checkouts)
          stateChangeTransition = checkOutSketch.add(input)
        } else {
          stateChangeTransition = Observable.empty()
        }
        return stateChangeTransition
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
          let input = OccurrencesInput(id: id, date: stateChangeUpdate.1.start, offset: stateChangeUpdate.1.offset, type: .checkins)
          stateChangeTransition = checkInSketch.add(input)
        } else {
          stateChangeTransition = Observable.empty()
        }
        return stateChangeTransition
      }
      .shareReplay(0)
  }
}

