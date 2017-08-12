import Foundation
import RxSwift

extension ObservableType where Self.E == Array<(updated: String, removed: String)> {
  func syncMerges(to occurrencesSketch: Occurrences) ->  Observable<(SketchUpdate<Histogram>, SketchUpdate<Bin>)> {
    var sketch = occurrencesSketch
    return self
      .flatMap { placesSketchUpdate -> Observable<(SketchUpdate<Histogram>, SketchUpdate<Bin>)> in
        let mergedUpdates = placesSketchUpdate.map { merge in
          return sketch.merge(merge.updated, withId: merge.removed)
        }
        return Observable.from(mergedUpdates)
    }
  }
}

extension ObservableType where Self.E == SketchUpdate<Cluster> {

  func syncAdditions(to occurrencesSketch: Occurrences, forType type: Histogram.ContainerType) -> Observable<(SketchUpdate<Histogram>, SketchUpdate<Bin>)> {
    return self
      .flatMap { placesSketchUpdate -> Observable<(SketchUpdate<Histogram>, SketchUpdate<Bin>)> in
        guard let added = placesSketchUpdate.added.first else { return Observable.empty() }
        let input = OccurrencesInput(id: added.id, date: added.lastUpdate, type: type)
        return occurrencesSketch.add(input)
      }
  }
//
//  func syncMerges(to occurrencesSketch: Occurrences) ->  Observable<(SketchUpdate<Histogram>, SketchUpdate<Bin>)> {
//    var sketch = occurrencesSketch
//    return self
//      .flatMap { placesSketchUpdate -> Observable<(SketchUpdate<Histogram>, SketchUpdate<Bin>)> in
//        let mergedUpdates = placesSketchUpdate.merged.map { merge in
//          return sketch.merge(merge.updated.id, withId: merge.removed.id)
//        }
//        return Observable.from(mergedUpdates)
//      }
//  }

  func syncRemovals(to occurrencesSketch: Occurrences) ->  Observable<(SketchUpdate<Histogram>, SketchUpdate<Bin>)> {
    var sketch = occurrencesSketch
    return self
      .flatMap { placesSketchUpdate -> Observable<(SketchUpdate<Histogram>, SketchUpdate<Bin>)> in
        let removedUpdates = placesSketchUpdate.removed.map { removed in
          return sketch.remove(byAssociation: removed.id)
        }
        return Observable.from(removedUpdates)
      }
  }
}

extension ObservableType where Self.E == DwellSummary {
  func syncOccurrence(to sketch: Occurrences, forType type: Histogram.ContainerType) -> Observable<(SketchUpdate<Histogram>, SketchUpdate<Bin>)> {
    return self
      .flatMap { dwellSummary -> Observable<(SketchUpdate<Histogram>, SketchUpdate<Bin>)> in
        return sketch.add(OccurrencesInput(id: dwellSummary.placeId, date: dwellSummary.endTimestamp, type: type))
      }
  }
}

extension ObservableType where Self.E == TripSummary {
  func syncOccurrence(to sketch: Occurrences, forType type: Histogram.ContainerType) -> Observable<(SketchUpdate<Histogram>, SketchUpdate<Bin>)> {
    return self
      .flatMap { tripSummary -> Observable<(SketchUpdate<Histogram>, SketchUpdate<Bin>)> in
        return sketch.add(OccurrencesInput(id: tripSummary.rightId, date: tripSummary.rightStart, type: type))
    }
  }
}
