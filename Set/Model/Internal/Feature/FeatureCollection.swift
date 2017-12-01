import Foundation

internal struct FeatureCollection: Codable {
  let id: String
  let features: [Feature]
  let created: Date

  init(id: String = UUID().uuidString, features: [Feature], created: Date = now) {
    self.id = id
    self.features = features
    self.created = created
  }

  func getVector(mask: [[Int]]? = nil) -> [Double] {
    let vector = features.map { $0.vector }.flatMap { $0 }
    guard let mask = mask?.flatMap({ $0 }) else {
      return vector
    }
    return zip(vector, mask).filter { $0.1 == 1 }.map { $0.0 }
  }

  func getHeader() -> [String] {
    return features.map { $0.header }.flatMap { $0 }
  }
}

extension FeatureCollection: Equatable {
  static func ==(lhs: FeatureCollection, rhs: FeatureCollection) -> Bool {
    return lhs.id == rhs.id
      && lhs.features == rhs.features
      && lhs.created == rhs.created
  }
}
