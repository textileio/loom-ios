import Foundation

typealias SetModelVector = [Float]

class SetModel {
  let featureTypes: [SetFeatureState.FeatureTypes]

  init(fromTypes types: SetFeatureState.FeatureTypes...) {
    self.featureTypes = types
  }

  func receive(features: [SetFeature?]) {

    // Features are received in the order they're requested
    vectorize(features)
  }

  func vectorize(_ features: [SetFeature?]) {
    let vector: SetModelVector = features.flatMap { $0 }.map { $0.vector }.flatMap { $0 }
    print(vector)
  }
  
}
