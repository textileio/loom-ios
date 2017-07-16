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
  let changed: Bool?
  let id: String

  var intVector: [Int] {
    return vector.map { Int($0) }
  }

  init(name: String, created: Date, header: [String], values: [Double], vector: FeatureVector, version: Int, association: String? = nil, changed: Bool? = nil, id: String = UUID().uuidString) {
    self.name = name
    self.created = created
    self.header = header
    self.values = values
    self.vector = vector
    self.version = version
    self.association = association
    self.changed = changed
    self.id = id
  }

  func copy(withId id: String) -> SetFeature {
    return SetFeature(name: name, created: created, header: header, values: values, vector: vector, version: version, association: association, changed: changed, id: id)
  }
}
