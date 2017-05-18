import Foundation

struct FeatureReducer: Feature {

  let features: [Feature]

  init(_ feature: Feature? = nil) {
    guard let feature = feature else {
      self.features = []
      return
    }
    self.features = [feature]
  }

  init(_ types: Feature.Type...) {
    guard let firstType = types.first else {
      self.features = []
      return
    }
    var features: [Feature] = [firstType.init(nil)]
    if types.count > 1 {
      for i in 1...types.count-1 {
        features.append(types[i].init(features[i-1]))
      }
    }
    self.features = features
  }

  func toVector() -> [Float] {
    var vector: [Float] = []
    for feature in features {
      vector += feature.toVector()
    }
    return vector
  }

}
