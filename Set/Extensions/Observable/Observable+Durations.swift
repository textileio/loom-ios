import RxSwift

extension ObservableType where Self.E == SketchUpdate<Transition> {
  func updateSketch(durations sketch: Durations) -> Observable<(SketchUpdate<Histogram>, SketchUpdate<Bin>)> {

    var durationsSketch = sketch

    return self
      .flatMap { transitionsUpdate -> Observable<(SketchUpdate<Histogram>, SketchUpdate<Bin>)> in

        let addDurationUpdates = transitionsUpdate.added.map { add -> (SketchUpdate<Histogram>, SketchUpdate<Bin>) in

          let input = DurationsInput(id: add.id, duration: add.value, type: .durations)
          return durationsSketch.add(input)
        }

        let mergeDurationUpdates = transitionsUpdate.merged.map { merge -> (SketchUpdate<Histogram>, SketchUpdate<Bin>) in
          let result = durationsSketch.merge(merge.updated.id, withId: merge.removed.id)
          return result
        }
        
        let removeDurationUpdates = transitionsUpdate.removed.map { remove -> (SketchUpdate<Histogram>, SketchUpdate<Bin>) in
          return durationsSketch.remove(byAssociation: remove.id)
        }

        var allUpdates = addDurationUpdates
        allUpdates.append(contentsOf: mergeDurationUpdates)
        allUpdates.append(contentsOf: removeDurationUpdates)

        return Observable.from(allUpdates)
      }
  }
}

extension ObservableType where Self.E == Array<(updated: String, removed: String)> {
  func syncMerges(to durationsSketch: Durations) -> Observable<(SketchUpdate<Histogram>, SketchUpdate<Bin>)> {
    var sketch = durationsSketch
    return self
      .flatMap { placesSketchUpdate -> Observable<(SketchUpdate<Histogram>, SketchUpdate<Bin>)> in
        let mergeDurationUpdates = placesSketchUpdate.map { merge in
          return sketch.merge(merge.updated, withId: merge.removed)
        }
        return Observable.from(mergeDurationUpdates)
    }
  }
}

extension ObservableType where Self.E == SketchUpdate<Cluster> {
//
//  func syncMerges(to durationsSketch: Durations) -> Observable<(SketchUpdate<Histogram>, SketchUpdate<Bin>)> {
//    var sketch = durationsSketch
//    return self
//      .flatMap { placesSketchUpdate -> Observable<(SketchUpdate<Histogram>, SketchUpdate<Bin>)> in
//        let mergeDurationUpdates = placesSketchUpdate.merged.map { merge in
//          return sketch.merge(merge.updated.id, withId: merge.removed.id)
//        }
//        return Observable.from(mergeDurationUpdates)
//      }
//  }

  func syncRemovals(to durationsSketch: Durations) ->  Observable<(SketchUpdate<Histogram>, SketchUpdate<Bin>)> {
    var sketch = durationsSketch
    return self
      .flatMap { placesSketchUpdate -> Observable<(SketchUpdate<Histogram>, SketchUpdate<Bin>)> in
        let removeDurationUpdates = placesSketchUpdate.removed.map { place in
          return sketch.remove(byAssociation: place.id)
        }
        return Observable.from(removeDurationUpdates)
      }
  }
}

extension ObservableType where Self.E == DwellSummary {
  func syncDuration(to sketch: Durations) -> Observable<(SketchUpdate<Histogram>, SketchUpdate<Bin>)> {
    return self
      .flatMap { dwellSummary in
        return sketch.add(DurationsInput(id: dwellSummary.placeId, duration: dwellSummary.duration, type: .dwelltimes))
    }
  }
}
