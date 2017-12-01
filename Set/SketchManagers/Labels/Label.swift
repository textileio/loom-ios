import Foundation

internal final class Label: Sketchable, Codable {
  /// String identifier
  var text:        String
  var association:  String
  var updated:      Date
  let created:      Date

  let id: String

  /// For Hashable
  var hashValue: Int {
    return id.hashValue
  }

  init(text: String, association: String, id: String? = nil) {
    self.id = id ?? UUID().uuidString
    self.text = text
    self.association = association
    self.created = now
    self.updated = now
  }

}

// MARK: Hashable
internal func == (lhs: Label, rhs: Label) -> Bool {
  return lhs.id == rhs.id }
internal func != (lhs: Label, rhs: Label) -> Bool {
  return !(lhs.id == rhs.id)
}
