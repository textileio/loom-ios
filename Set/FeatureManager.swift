import Foundation
import RxSwift

internal final class FeatureManager: Updatable {

  private(set) var state: FeatureState = FeatureState()

  lazy private(set) var stateCollection: Observable<FeatureCollection> = self.latestStateCollection
    .asObservable()
    .filter { $0 != nil }
    .map { $0! }
    .share()

  let latestStateCollection: Variable<FeatureCollection?> = Variable(nil)

  func update() {
    state.update(atDate: now)

    // Update latest state as a feature collection
//    var features: [Feature] = []
//    for (_, feature) in state {
//      features.append(feature.copy(withId: feature.name))
//    }
//    latestStateCollection.value = FeatureCollection(features: features, created: result.updated, id: "feature_state")
  }

//  func getHotBinIndex(forFeature name: String) -> Int? {
//    guard let feature = state[name],
//          let max = feature.vector.max(),
//          let bin = feature.vector.index(of: max)
//    else { return nil }
//    return bin
//  }

}
