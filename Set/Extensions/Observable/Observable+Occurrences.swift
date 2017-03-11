import Foundation
import RxSwift
import Sketches

extension ObservableType where Self.E == SketchUpdate<Place> {
  func updateSketch(occurrences sketch: Occurrences) -> Observable<(SketchUpdate<Histogram>, SketchUpdate<Bin>)> {

    var occurrencesSketch = sketch

    return self
      .flatMap { placesSketchUpdate -> Observable<(SketchUpdate<Histogram>, SketchUpdate<Bin>)> in

        let addOccurrenceUpdates: (SketchUpdate<Histogram>, SketchUpdate<Bin>)?
        if let added = placesSketchUpdate.added.first {
          let input = OccurrencesInput(id: added.id, date: added.lastUpdate, type: .occurrences)
          addOccurrenceUpdates = occurrencesSketch.add(input)
        } else {
          addOccurrenceUpdates = nil
        }
        for merge in placesSketchUpdate.merged {
          print("Merge", merge.0.id, merge.1.id)
        }
        let mergeOccurrenceUpdates = placesSketchUpdate.merged.map { merge in
          return occurrencesSketch.merge(merge.0.id, withId: merge.1.id)
        }

        var allUpdates = addOccurrenceUpdates != nil ? [addOccurrenceUpdates!] : []
        allUpdates.append(contentsOf: mergeOccurrenceUpdates)

        return Observable.from(allUpdates)
      }
      .shareReplay(0)
  }
}
