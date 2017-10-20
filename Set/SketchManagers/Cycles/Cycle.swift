import Foundation

internal final class Cycle: Sketchable {
  var initialAssociation:   String
  var transitionIds:        [String]
  var observations:         Int
  var lastObserved:         Date
  var updated:              Date
  let created:              Date

  let id: String

  /// For Hashable
  var hashValue: Int {
    return id.hashValue
  }

  init(initialAssociation: String, observations: Int = 0, transitionIds: [String] = [], id: String? = nil) {
    self.id = id ?? UUID().uuidString
    self.initialAssociation = initialAssociation
    self.transitionIds = transitionIds
    self.observations = observations
    self.lastObserved = now
    self.created = now
    self.updated = now
  }

}

// MARK: Hashable
internal func == (lhs: Cycle, rhs: Cycle) -> Bool {
  return lhs.id == rhs.id }
internal func != (lhs: Cycle, rhs: Cycle) -> Bool {
  return !(lhs.id == rhs.id)
}

