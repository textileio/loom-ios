import Foundation

internal struct Feature {
  let name: String
  let created: Date
  let header: [String]
  let vector: [Double]
  let version: Int
  let association: String?
  let id: String
  let tickId: String // not persisted

  init(name: String, created: Date, header: [String], vector: [Double], version: Int = 1, association: String? = nil, tickId: String = UUID().uuidString, id: String = UUID().uuidString) {
    self.name = name
    self.created = created
    self.header = header
    self.vector = vector
    self.version = version
    self.association = association
    self.id = id
    self.tickId = tickId
  }

}
