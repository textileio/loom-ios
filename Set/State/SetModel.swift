import Foundation

class SetModel {
  let featureTypes: [SetFeatureState.FeatureTypes]

  init(fromTypes types: SetFeatureState.FeatureTypes...) {
    self.featureTypes = types
    //    for type in featureTypes {
    //      SwiftEventBus.onMainThread(self, name: type.rawValue) { result in
    //        let feature: Feature = result.object as! Feature
    //        print(feature)
    //      }
    //    }
  }

  func receive(features: [SetFeature?]) {
    vectorize(features)
  }

  func vectorize(_ features: [SetFeature?]) {
    let vector: Vector = features.flatMap { $0 }.map { $0.vector }.flatMap { $0 }
    print(vector)
  }
  
}
