import Foundation

internal struct Feature {
  let id: String
  let name: String
  let created: Date
  let header: [String]
  let vector: [Double]
  let version: Int
  let association: String?
  let tickId: String? // not persisted
  let placeHolder: Bool // not persisted

  init(id: String = UUID().uuidString, name: String, created: Date, header: [String], vector: [Double], version: Int = 1, association: String? = nil, tickId: String? = nil, placeHolder: Bool = false) {
    self.id = id
    self.name = name
    self.created = created
    self.header = header
    self.vector = vector
    self.version = version
    self.association = association
    self.tickId = tickId
    self.placeHolder = placeHolder
  }

  static func placeHolder(tickId: String) -> Feature {
    return Feature(name: "", created: now, header: [], vector: [], tickId: tickId, placeHolder: true)
  }
}
