import Foundation

final class Label: Sketchable {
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
    self.created = Date()
    self.updated = Date()
  }

}

// MARK: Hashable
func == (lhs: Label, rhs: Label) -> Bool {
  return lhs.id == rhs.id }
func != (lhs: Label, rhs: Label) -> Bool {
  return !(lhs.id == rhs.id)
}
