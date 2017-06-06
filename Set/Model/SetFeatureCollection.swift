import Foundation

internal struct SetFeatureCollection {
  let features: [SetFeature]
  let created: Date
  let id: String

  init(features: [SetFeature], created: Date, id: String = UUID().uuidString) {
    self.features = features
    self.created = created
    self.id = id
  }

  func toVector() -> FeatureVector {
    return features.map { $0.vector }.flatMap { $0 }
  }

  func get(byName name: String) -> SetFeature? {
    return features.first(where: { $0.name == name })
  }
}
