import Foundation
import RxSwift
import Sketches

extension ObservableType where Self.E == SketchUpdate<Place> {
  func updateSketch(weekdays sketch: Occurrences) -> Observable<(SketchUpdate<Histogram>, SketchUpdate<Bin>)> {

    var weekDaySketch = sketch

    return self
      .flatMap { placesSketchUpdate -> Observable<(SketchUpdate<Histogram>, SketchUpdate<Bin>)> in

        let addWeekDayUpdates: (SketchUpdate<Histogram>, SketchUpdate<Bin>)?
        if let added = placesSketchUpdate.added.first {
          let input = OccurrencesInput(id: added.id, date: added.lastUpdate, type: .weekdays)
          addWeekDayUpdates = weekDaySketch.add(input)
        } else {
          addWeekDayUpdates = nil
        }

        let mergeWeekDayUpdates = placesSketchUpdate.merged.map { merge in
          return weekDaySketch.merge(merge.0.id, withId: merge.1.id) // WHY IS THIS MUTATING AND ADD ISN'T?
        }

        // TODO: Is there any reason to merge the updates from add and merge here instead of concatenating them?

        var allUpdates = addWeekDayUpdates != nil ? [addWeekDayUpdates!] : []
        allUpdates.append(contentsOf: mergeWeekDayUpdates)

        return Observable.from(allUpdates)
        
      }
      .shareReplay(0)
  }
}
