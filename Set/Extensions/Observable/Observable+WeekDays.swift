import Foundation
import RxSwift
import Sketches

extension ObservableType where Self.E == SketchUpdate<Place> {
  func updateSketch(weekDays sketch: Occurrences) ->  Observable<(SketchUpdate<Histogram>, SketchUpdate<Bin>)> {
    var weekDaySketch = sketch
    return self
      .flatMap { placesSketchUpdate -> Observable<(SketchUpdate<Histogram>, SketchUpdate<Bin>)> in
        // Note: A place update will never have more than one merge
        let mergeWeekDayUpdates = placesSketchUpdate.merged.map { merge in
          return weekDaySketch.merge(merge.0.id, withId: merge.1.id)
        }
        return Observable.from(mergeWeekDayUpdates)
      }
      .shareReplay(0)
  }
}

extension ObservableType where Self.E == (SetTransitionState, SetTransitionState) {
  func updateSketch(weekDays weekDaySketch: Occurrences) ->  Observable<(SketchUpdate<Histogram>, SketchUpdate<Bin>)> {
    return self
      .flatMap { stateChangeUpdate -> Observable<(SketchUpdate<Histogram>, SketchUpdate<Bin>)> in
        let weekdayAddition: Observable<(SketchUpdate<Histogram>, SketchUpdate<Bin>)>
        if let id = stateChangeUpdate.1.id {
          let input = OccurrencesInput(id: id, date: stateChangeUpdate.1.start, type: .weekdays)
          weekdayAddition = weekDaySketch.add(input)
        } else {
          weekdayAddition = Observable.empty()
        }
        return weekdayAddition
      }
      .shareReplay(0)
  }
}

