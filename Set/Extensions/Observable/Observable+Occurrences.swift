import Foundation
import RxSwift

extension ObservableType where Self.E == SketchUpdate<Place> {
  func updateSketch(occurrences sketch: Occurrences) -> Observable<(SketchUpdate<Histogram>, SketchUpdate<Bin>)> {

    var occurrencesSketch = sketch

    return self
      .flatMap { placesSketchUpdate -> Observable<(SketchUpdate<Histogram>, SketchUpdate<Bin>)> in

        let addOccurrenceUpdates: (SketchUpdate<Histogram>, SketchUpdate<Bin>)?
        if let added = placesSketchUpdate.added.first {
          let offset = TimeZone.current.secondsFromGMT()
          let input = OccurrencesInput(id: added.id, date: added.lastUpdate, offset: offset, type: .occurrences)
          addOccurrenceUpdates = occurrencesSketch.add(input)
        } else {
          addOccurrenceUpdates = nil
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
