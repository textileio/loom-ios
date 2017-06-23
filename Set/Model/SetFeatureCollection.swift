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

  func toVector(withMask mask: [Int]? = nil) -> FeatureVector {
    let vector = features.map { $0.vector }.flatMap { $0 }
    guard let mask = mask else { return vector }
    return zip(vector, mask).filter{ $0.1 == 1 }.map{ $0.0 }
  }

  func get(byName name: String) -> SetFeature? {
    return features.first(where: { $0.name == name })
  }
}
