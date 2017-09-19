import Foundation

internal struct Feature {
  let name: String
  let created: Date
  let header: [String]
  let vector: [Double]
  let version: Int
  let association: String?
  let id: String

  var intVector: [Int] {
    return vector.map { Int($0) }
  }

  init(name: String, created: Date, header: [String], vector: [Double], version: Int = 1, association: String? = nil, id: String = UUID().uuidString) {
    self.name = name
    self.created = created
    self.header = header
    self.vector = vector
    self.version = version
    self.association = association
    self.id = id
  }

  func copy(withId id: String) -> Feature {
    return Feature(name: name, created: created, header: header, vector: vector, version: version, association: association, id: id)
  }

}
