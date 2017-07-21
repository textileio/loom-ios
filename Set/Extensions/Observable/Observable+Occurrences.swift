import Foundation
import RxSwift

extension ObservableType where Self.E == SketchUpdate<Cluster> {

  func syncAdditions(to occurrencesSketch: Occurrences, forType type: Histogram.ContainerType) -> Observable<(SketchUpdate<Histogram>, SketchUpdate<Bin>)> {
    return self
      .flatMap { placesSketchUpdate -> Observable<(SketchUpdate<Histogram>, SketchUpdate<Bin>)> in
        guard let added = placesSketchUpdate.added.first else { return Observable.empty() }
        let offset = TimeZone.current.secondsFromGMT()
        let input = OccurrencesInput(id: added.id, date: added.lastUpdate, offset: offset, type: type)
        return occurrencesSketch.add(input)
      }
  }

  func syncMerges(to occurrencesSketch: Occurrences) ->  Observable<(SketchUpdate<Histogram>, SketchUpdate<Bin>)> {
    var sketch = occurrencesSketch
    return self
      .flatMap { placesSketchUpdate -> Observable<(SketchUpdate<Histogram>, SketchUpdate<Bin>)> in
        let mergedUpdates = placesSketchUpdate.merged.map { merge in
          return sketch.merge(merge.updated.id, withId: merge.removed.id)
        }
        return Observable.from(mergedUpdates)
      }
  }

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

extension ObservableType where Self.E == SetTransitionState {
  func syncOccurrence(to sketch: Occurrences, forType type: Histogram.ContainerType, dateSelector: @escaping (SetTransitionState) -> Date) -> Observable<(SketchUpdate<Histogram>, SketchUpdate<Bin>)> {
    return self
      .flatMap { state -> Observable<(SketchUpdate<Histogram>, SketchUpdate<Bin>)> in
        guard let id = state.id  else { return Observable.empty() }
        return sketch.add(OccurrencesInput(id: id, date: dateSelector(state), offset: state.offset, type: type))
      }
  }
}
