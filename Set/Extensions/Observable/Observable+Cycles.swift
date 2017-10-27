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

        if sketch.id == "work-cycles-sketch" {
          print("")
          print("PAIRS:", TICKCOUNTER)
          print("")
          for m in clusterUpdates {
            print(TICKCOUNTER, m.updated, m.removed)
          }
          print("")
          print("MERGE SEQUENCE")
          print("original:")
          for c in sketch.cycles {
            print(c.sequenceId)
          }
          print("")
        }

        let mergedUpdates = clusterUpdates.map { merge in
          return sketch.merge(merge.updated, withId: merge.removed)
        }

        if sketch.id == "work-cycles-sketch" {
          print("final:")
          for c in sketch.cycles {
            print(c.sequenceId)
          }
          print("")
        }
        return Observable.from(mergedUpdates)
    }
  }
}

extension ObservableType where Self.E == [String] {
  func syncRemovals(to sketch: Cycles) -> Observable<SketchUpdate<Cycle>> {
    return self
      .flatMap { genericRemovals -> Observable<SketchUpdate<Cycle>> in
        let removals = genericRemovals.map { removeId -> SketchUpdate<Cycle> in
          if sketch.id == "work-cycles-sketch" {
            print("")
            print("remove:", TICKCOUNTER, removeId)
            print("")
          }
          return sketch.remove(byAssociation: removeId)
        }
        return Observable.from(removals)
    }
  }
}
//
//extension ObservableType where Self.E == SketchUpdate<Cluster> {
//  func syncRemovals(to sketch: Cycles) -> Observable<(SketchUpdate<Cycle>)> {
//    return self
//      .flatMap { clusterUpdates -> Observable<(SketchUpdate<Cycle>)> in
//        let removedUpdates = clusterUpdates.removed.map { removed -> SketchUpdate<Cycle> in
//          if sketch.id == "work-cycles-sketch" {
//            print("")
//            print("remove:", TICKCOUNTER, removed.id)
//            print("")
//          }
//          return sketch.remove(byAssociation: removed.id)
//        }
//        return Observable.from(removedUpdates)
//    }
//  }
//}

extension ObservableType where Self.E == TripSummary {
  func updateSketch(cycles sketch: Cycles, places: Clusters) -> Observable<(SketchUpdate<Cycle>)> {
    return self
      .flatMap { tripSummary -> Observable<(SketchUpdate<Cycle>)> in
        if sketch.id == "work-cycles-sketch" {
          print("ON", TICKCOUNTER)
          print("from", tripSummary.leftId, "to", tripSummary.rightId, "d", tripSummary.tripDuration)
          print("from", places.find(byId: tripSummary.leftId)?.median)
          print("to", places.find(byId: tripSummary.rightId)?.median)
          for p in places.clusters {
            print(p.median[1], ",", p.median[0], p.mass, p.id, p.predictedParent)
          }
        }
        return sketch.add(tripSummary)
    }
  }
}
