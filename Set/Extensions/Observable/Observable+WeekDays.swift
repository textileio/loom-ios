import Foundation
import RxSwift

extension ObservableType where Self.E == (SetTransitionState, SetTransitionState) {
  func updateSketch(weekDays weekDaySketch: Occurrences) ->  Observable<(SketchUpdate<Histogram>, SketchUpdate<Bin>)> {
    return self
      .flatMap { stateChangeUpdate -> Observable<(SketchUpdate<Histogram>, SketchUpdate<Bin>)> in
        let weekdayAddition: Observable<(SketchUpdate<Histogram>, SketchUpdate<Bin>)>
        if let id = stateChangeUpdate.1.id {
          let input = OccurrencesInput(id: id, date: stateChangeUpdate.1.start, offset: stateChangeUpdate.1.offset, type: .weekdays)
          weekdayAddition = weekDaySketch.add(input)
        } else {
          weekdayAddition = Observable.empty()
        }
        return weekdayAddition
      }
      .shareReplay(0)
  }
}

