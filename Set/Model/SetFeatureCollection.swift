import Foundation

internal struct SetFeatureCollection {
  let forModel: String
  let features: [SetFeature]
  let created: Date

  func toVector() -> FeatureVector {
    return features.map { $0.vector }.flatMap { $0 }
  }
}
