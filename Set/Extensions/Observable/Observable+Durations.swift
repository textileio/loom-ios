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
          let result = durationsSketch.merge(merge.0.id, withId: merge.1.id)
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
      .share()
  }
}

extension ObservableType where Self.E == SketchUpdate<Place> {

  func syncAdditions(to durationsSketch: Durations, forType type: Histogram.ContainerType) -> Observable<(SketchUpdate<Histogram>, SketchUpdate<Bin>)> {
    return self
      .flatMap { placesSketchUpdate -> Observable<(SketchUpdate<Histogram>, SketchUpdate<Bin>)> in
        guard let added = placesSketchUpdate.added.first else { return Observable.empty() }
        let input = DurationsInput(id: added.id, duration: nil, type: .dwelltimes)
        return durationsSketch.add(input)
      }
      .share()
  }

  func syncMerges(to durationsSketch: Durations) ->  Observable<(SketchUpdate<Histogram>, SketchUpdate<Bin>)> {
    var sketch = durationsSketch
    return self
      .flatMap { placesSketchUpdate -> Observable<(SketchUpdate<Histogram>, SketchUpdate<Bin>)> in
        let mergeDurationUpdates = placesSketchUpdate.merged.map { merge in
          return sketch.merge(merge.0.id, withId: merge.1.id)
        }
        return Observable.from(mergeDurationUpdates)
      }
      .share()
  }
}

extension ObservableType where Self.E == SetTransitionState {
  func syncDuration(to sketch: Durations, forType type: Histogram.ContainerType) -> Observable<(SketchUpdate<Histogram>, SketchUpdate<Bin>)> {
    return self
      .flatMap { state -> Observable<(SketchUpdate<Histogram>, SketchUpdate<Bin>)> in
        guard let id = state.id  else { return Observable.empty() }
        return sketch.add(DurationsInput(id: id, duration: state.duration, type: .dwelltimes))
      }
      .share()
  }
}
