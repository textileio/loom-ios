import Foundation

internal struct Feature: Codable {
  let id: String
  let name: String
  let created: Date
  let header: [String]
  let vector: [Double]
  let version: Int
  let association: String?

  init(id: String = UUID().uuidString, name: String, created: Date, header: [String], vector: [Double], version: Int = 1, association: String? = nil) {
    self.id = id
    self.name = name
    self.created = created
    self.header = header
    self.vector = vector
    self.version = version
    self.association = association
  }
}

extension Feature: Equatable {
  static func ==(lhs: Feature, rhs: Feature) -> Bool {
    return lhs.id == rhs.id
      && lhs.name == rhs.name
      && lhs.created == rhs.created
      && lhs.header == rhs.header
      && lhs.vector == rhs.vector
      && lhs.version == rhs.version
      && lhs.association == rhs.association
  }
}
