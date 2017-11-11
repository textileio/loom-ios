//import Foundation
//
//extension ObservableType where Self.E == [(updated: String, removed: String)] {
//  func syncMerges(to labelsSketch: Labels) -> Observable<SketchUpdate<Label>> {
//    return self
//      .flatMap { genericUpdate -> Observable<SketchUpdate<Label>> in
//        let labelsSketchMerges = genericUpdate.map { merge -> SketchUpdate<Label> in
//          return labelsSketch.merge(merge.updated, withId: merge.removed)
//        }
//        return Observable.from(labelsSketchMerges)
//    }
//  }
//}
//
//extension ObservableType where Self.E == [String] {
//  func syncRemovals(to labelsSketch: Labels) -> Observable<SketchUpdate<Label>> {
//    return self
//      .flatMap { genericRemovals -> Observable<SketchUpdate<Label>> in
//        let removals = genericRemovals.map { removeId -> SketchUpdate<Label> in
//          return labelsSketch.remove(byAssociation: removeId)
//        }
//        return Observable.from(removals)
//    }
//  }
//}
