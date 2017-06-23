import Foundation

internal typealias FeatureVector = [Double]

// A set of feature type names and their columns as 1 hot masks.
internal typealias FeatureVectorMask = (name: String, mask: [Int])

internal struct SetFeature {
  let name: String
  let created: Date
  let header: [String]
  let values: [Double]
  let vector: FeatureVector
  let version: Int
  let association: String?
  let id: String

  init(name: String, created: Date, header: [String], values: [Double], vector: FeatureVector, version: Int, association: String? = nil, id: String = UUID().uuidString) {
    self.name = name
    self.created = created
    self.header = header
    self.values = values
    self.vector = vector
    self.version = version
    self.association = association
    self.id = id
  }
}
