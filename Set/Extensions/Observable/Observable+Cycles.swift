//import Foundation
//
//extension ObservableType where Self.E == HomeWorkFF2BinNeuralNet.E? {
//  func updateHome(cycles sketch: Cycles, instance: SetSDK = SetSDK.instance) -> Observable<(SketchUpdate<Cycle>)> {
//    return self
//      .map { state -> SketchUpdate<Cycle>? in
//        guard let state = state,
//          case .home(let home) = state.0 else {
//            return nil
//        }
//        return sketch.setInitialAssociation(initialAssociation: home.id)
//      }
//      .filter { $0 != nil }.map { $0! }
//  }
//}
//
//extension ObservableType where Self.E == [(updated: String, removed: String)] {
//  func syncMerges(to sketch: Cycles) -> Observable<(SketchUpdate<Cycle>)> {
//    return self
//      .flatMap { clusterUpdates -> Observable<(SketchUpdate<Cycle>)> in
//        let mergedUpdates = clusterUpdates.map { merge -> SketchUpdate<Cycle> in
//          return sketch.merge(merge.updated, withId: merge.removed)
//        }
//        return Observable.from(mergedUpdates)
//    }
//  }
//}
//
//extension ObservableType where Self.E == [String] {
//  func syncRemovals(to sketch: Cycles) -> Observable<SketchUpdate<Cycle>> {
//    return self
//      .flatMap { genericRemovals -> Observable<SketchUpdate<Cycle>> in
//        let removals = genericRemovals.map { removeId -> SketchUpdate<Cycle> in
//          return sketch.remove(byAssociation: removeId)
//        }
//        return Observable.from(removals)
//    }
//  }
//}
//
//extension ObservableType where Self.E == TripSummary {
//  func updateSketch(cycles sketch: Cycles, places: Clusters) -> Observable<(SketchUpdate<Cycle>)> {
//    return self
//      .flatMap { tripSummary -> Observable<(SketchUpdate<Cycle>)> in
//        return sketch.add(tripSummary)
//    }
//  }
//}
