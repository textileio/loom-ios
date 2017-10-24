import Foundation

internal final class Cycle: Sketchable {
  // state id of the start/end of the cycle
  var initialAssociation:   String
  // an array of strictly ordered transitions IDs
  var states:          [String]
  // count of how many times we've seen this cycle
  var observations:         Int
  // Has the cycle been closed (returned back to initialAssociation)
  var duration:             Double
  var closed:               Bool
  var updated:              Date
  let created:              Date

  let id: String

  /*
   rightId of the transition that is most recent in the cycle
   */

  var rightMostId: String? {
    return states.last
  }

//  var rightMostId: String? {
//    guard let latest = transitions.last, let rightId = latest.components(separatedBy: "->").last else {
//      return nil
//    }
//    return rightId
//  }

  /* A unique ID for any full cycle. This method could be improved later */
  var sequenceId: String {
    return states.joined()
  }

  /// For Hashable
  var hashValue: Int {
    return id.hashValue
  }

  init(initialAssociation: String, observations: Int = 0, states: [String] = [], id: String? = nil) {
    self.id = id ?? UUID().uuidString
    self.initialAssociation = initialAssociation
    self.states = states
    self.observations = observations
    self.duration = 0.0
    self.closed = false
    self.updated = now
    self.created = now
  }

  func insert(state: String, updated: Date, duration: Double? = nil) {
    self.updated = updated
    self.states.append(state)
    if let d = duration, closed == false {
      self.duration += d
    }
  }
}

// MARK: Hashable
internal func == (lhs: Cycle, rhs: Cycle) -> Bool {
  return lhs.id == rhs.id }
internal func != (lhs: Cycle, rhs: Cycle) -> Bool {
  return !(lhs.id == rhs.id)
}

