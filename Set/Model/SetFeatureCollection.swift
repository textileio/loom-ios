import Foundation

internal struct SetFeatureCollection {
  let forNet: String
  let features: [SetFeature]
  let created: Date

  func toVector() -> FeatureVector {
    return features.map { $0.vector }.flatMap { $0 }
  }

  func get(byName name: String) -> SetFeature? {
    return features.first(where: { $0.name == name })
  }
}
