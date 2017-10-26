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

extension ObservableType where Self.E == SketchUpdate<Cluster> {
  func syncRemovals(to sketch: Cycles) -> Observable<(SketchUpdate<Cycle>)> {
    return self
      .flatMap { clusterUpdates -> Observable<(SketchUpdate<Cycle>)> in
        let removedUpdates = clusterUpdates.removed.map { removed -> SketchUpdate<Cycle> in
          if sketch.id == "work-cycles-sketch" {
            print("")
            print("remove:", TICKCOUNTER, removed.id)
            print("")
          }
          return sketch.remove(byAssociation: removed.id)
        }
        return Observable.from(removedUpdates)
    }
  }
}

extension ObservableType where Self.E == TripSummary {
  func updateSketch(cycles sketch: Cycles, places: Clusters) -> Observable<(SketchUpdate<Cycle>)> {
    return self
      .flatMap { tripSummary -> Observable<(SketchUpdate<Cycle>)> in
        if sketch.id == "work-cycles-sketch" {
          print("ON", TICKCOUNTER)
          print("from", tripSummary.leftId, "to", tripSummary.rightId, "d", tripSummary.tripDuration)
          print("from", places.find(byId: tripSummary.leftId)?.median)
          print("to", places.find(byId: tripSummary.rightId)?.median)
        }
        return sketch.add(tripSummary)
    }
  }
}


//
//extension ObservableType where Self.E == ([(updated: String, removed: String)], SketchUpdate<Cluster>, TripSummary) {
//  func updateSketch(cycles sketch: Cycles, places: Clusters) -> Observable<(SketchUpdate<Cycle>)> {
//    return self
//      .flatMap { (clusterUpdates, clusterRemovals, tripSummary) -> Observable<(SketchUpdate<Cycle>)> in
//
//        // MERGES
//
//        if sketch.id == "work-cycles-sketch" {
//          print("PAIRS:")
//          print("")
//          for m in clusterUpdates {
//            print(TICKCOUNTER, m.updated, m.removed)
//          }
//          print("")
//          print("MERGE SEQUENCE")
//          print("original:")
//          for c in sketch.cycles {
//            print(c.sequenceId)
//          }
//          print("")
//        }
//
//        let mergedUpdates: [SketchUpdate<Cycle>] = clusterUpdates.map { merge in
//          return sketch.merge(merge.updated, withId: merge.removed)
//        }
//        let flatMerged: SketchUpdate<Cycle> = SketchUpdate.merge(mergedUpdates)
//
//        if sketch.id == "work-cycles-sketch" {
//          print("final:")
//          for c in sketch.cycles {
//            print(c.sequenceId)
//          }
//          print("")
//        }
//
//        // REMOVALS
//        let removedUpdates: [SketchUpdate<Cycle>] = clusterRemovals.removed.map { removed in
//          return sketch.remove(byAssociation: removed.id)
//        }
//        let flatRemoved: SketchUpdate<Cycle> = SketchUpdate.merge(removedUpdates)
//
//        // ADDITIONS
//        let additions: SketchUpdate<Cycle> = sketch.add(tripSummary)
//
//        print("ON", TICKCOUNTER)
//        print("from", tripSummary.leftId, "to", tripSummary.rightId, "d", tripSummary.tripDuration)
//        print("from", places.find(byId: tripSummary.leftId)?.median)
//        print("to", places.find(byId: tripSummary.rightId)?.median)
//
//
//        // JOIN
//        let result: SketchUpdate<Cycle> = SketchUpdate.merge([flatMerged, flatRemoved, additions])
//
//        // RETURN
//        return Observable.of(result)
//    }
//  }
//}

