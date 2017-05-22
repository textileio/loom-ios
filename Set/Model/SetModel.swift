import Foundation

typealias SetModelVector = [Float]

class SetModel {
  let featureTypes: [FeatureState.FeatureTypes]

  init(fromTypes types: FeatureState.FeatureTypes...) {
    self.featureTypes = types
  }

  init(fromTypes types: [FeatureState.FeatureTypes]) {
    self.featureTypes = types
  }

  func receive(features: [SetFeature?], receivedAt at: Date) {

    // Features are received in the order they're requested
    _ = vectorize(features)

    // Write to realm...
  }

  func vectorize(_ features: [SetFeature?]) -> SetModelVector {
    return features.flatMap { $0 }.map { $0.vector }.flatMap { $0 }
  }
  
}
