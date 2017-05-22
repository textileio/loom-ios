import Foundation

typealias SetModelVector = [Float]

class SetModel {
  let featureTypes: [SetFeatureState.FeatureTypes]

  init(fromTypes types: SetFeatureState.FeatureTypes...) {
    self.featureTypes = types
  }

  init(fromTypes types: [SetFeatureState.FeatureTypes]) {
    self.featureTypes = types
  }

  func receive(features: [SetFeature?]) {

    // Features are received in the order they're requested
    _ = vectorize(features)

    // Write to realm...
  }

  func vectorize(_ features: [SetFeature?]) -> SetModelVector {
    return features.flatMap { $0 }.map { $0.vector }.flatMap { $0 }
  }
  
}
