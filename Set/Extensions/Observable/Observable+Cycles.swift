import Foundation

extension ObservableType where Self.E == HomeWorkFF2BinNeuralNet.E? {
  func updateHome(cycles sketch: Cycles, instance: SetSDK = SetSDK.instance) -> Observable<(SketchUpdate<Cycle>)> {
    return self
      .map { state -> SketchUpdate<Cycle>? in
        guard let state = state,
          case .home(let home) = state.0 else {
            return nil
        }
        return sketch.setInitialAssociation(initialAssociation: home.id)
      }
      .filter { $0 != nil }.map { $0! }
  }
}

extension ObservableType where Self.E == [(updated: String, removed: String)] {
  func syncMerges(to sketch: Cycles) -> Observable<(SketchUpdate<Cycle>)> {
    return self
      .flatMap { clusterUpdates -> Observable<(SketchUpdate<Cycle>)> in
        let mergedUpdates = clusterUpdates.map { merge in
          return sketch.merge(merge.updated, withId: merge.removed)
        }
        return Observable.from(mergedUpdates)
    }
  }
}

extension ObservableType where Self.E == SketchUpdate<Cluster> {
  func syncRemovals(to sketch: Cycles) -> Observable<(SketchUpdate<Cycle>)> {
    return self
      .flatMap { clusterUpdates -> Observable<(SketchUpdate<Cycle>)> in
        let removedUpdates = clusterUpdates.removed.map { removed in
          return sketch.remove(byAssociation: removed.id)
        }
        return Observable.from(removedUpdates)
    }
  }
}

extension ObservableType where Self.E == TripSummary {
  func updateSketch(transitions transitionsSketch: Transitions) -> Observable<SketchUpdate<Transition>> {
    return self
      .flatMap { tripSummary -> Observable<SketchUpdate<Transition>> in
        guard let dwellDuration = tripSummary.dwellDuration else { return Observable.empty() }
        let input = TransitionsInput(
          leftId: tripSummary.leftId,
          rightId: tripSummary.rightId,
          value: dwellDuration,
          between: tripSummary.tripDuration,
          created: tripSummary.rightStart
        )
        print("from", tripSummary.leftId, "to", tripSummary.rightId, "d", tripSummary.tripDuration)
        return transitionsSketch.add(input)
    }
  }
}

extension ObservableType where Self.E == SketchUpdate<Transition> {
  func updateSketch(cycles sketch: Cycles) -> Observable<(SketchUpdate<Cycle>)> {
    return self
      .flatMap { transitionsUpdate -> Observable<(SketchUpdate<Cycle>)> in

        let cycleAdditions = transitionsUpdate.added.map { addition -> SketchUpdate<Cycle> in
          return sketch.add(addition)
        }

        return Observable.from(cycleAdditions)
    }
  }
}

