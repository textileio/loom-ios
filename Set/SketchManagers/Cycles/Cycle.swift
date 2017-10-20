import Foundation

internal struct OrderedTransition {
  let transitionId: String
  var position: Int
}

internal final class Cycle: Sketchable {
  // state id of the start/end of the cycle
  var initialAssociation:   String
  // an array of strictly ordered transitions
  var transitions:          [OrderedTransition]
  // count of how many times we've seen this cycle
  var observations:         Int
  // Has the cycle been closed (returned back to initialAssociation)
  var closed:               Bool
  var updated:              Date
  let created:              Date

  let id: String

  /*
   rightId of the transition that is most recent in the cycle
   */
  var rightMostId: String? {
    guard let latest = transitions.max (by: { $0.position < $1.position }), let rightId = latest.transitionId.components(separatedBy: "->").last else {
      return nil
    }
    return rightId
  }

  /* A unique ID for any full cycle. This method could be improved later */
  var sequenceId: String {
    return transitions.map{ $0.transitionId }.joined()
  }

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
    self.updated = now
    self.created = now
  }

  func insert(_ transition: Transition) {
    var position = 0
    if let (_, lastTransition) = self.transitions.enumerated().max(by: { $0.element.position < $1.element.position }) {
      position = lastTransition.position + 1
    }
    self.updated = transition.lastObserved
    // add the transition to our list
    self.transitions.append(OrderedTransition(transitionId: transition.id, position: position))
  }
}

// MARK: Hashable
internal func == (lhs: Cycle, rhs: Cycle) -> Bool {
  return lhs.id == rhs.id }
internal func != (lhs: Cycle, rhs: Cycle) -> Bool {
  return !(lhs.id == rhs.id)
}

