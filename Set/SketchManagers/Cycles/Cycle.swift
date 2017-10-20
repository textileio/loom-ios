import Foundation

internal struct OrderedTransition {
  let transitionId: String
  let position: Int
}

internal final class Cycle: Sketchable {
  // state id of the start/end of the cycle
  var initialAssociation:   String
  // an array of all transitions
  var transitions:        [OrderedTransition]
  // count of how many times we've seen this cycle
  var observations:         Int
  // Has the cycle been closed (returned back to initialAssociation
  let closed:               Bool
  var lastObserved:         Date
  var updated:              Date
  let created:              Date

  let id: String

  /// For Hashable
  var hashValue: Int {
    return id.hashValue
  }

  init(initialAssociation: String, observations: Int = 0, transitions: [OrderedTransition] = [], id: String? = nil) {
    self.id = id ?? UUID().uuidString
    self.initialAssociation = initialAssociation
    self.transitions = transitions
    self.observations = observations
    self.closed = false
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

