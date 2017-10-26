import Foundation

internal final class Cycle: Sketchable {
  // state id of the start/end of the cycle
  var initialAssociation:   String
  // an array of strictly ordered transitions IDs
  var states:               [String]
  // Time offsets from the lefthand state departure
  var offsets:              [Double]
  // count of how many times we've seen this cycle
  var observations:         Int
  // Has the cycle been closed (returned back to initialAssociation)
  var duration:             Double
  var closed:               Bool
  var updated:              Date
  let created:              Date

  // probably a temporary method of improving predictions
  var weekends:             Bool
  var weekdays:             Bool

  let id: String

  /*
   rightId of the transition that is most recent in the cycle
   */

  var rightMostId: String? {
    return states.last
  }

  /* A unique ID for any full cycle. This method could be improved later */
  var sequenceId: String {
    return states.joined()
  }

  /// For Hashable
  var hashValue: Int {
    return id.hashValue
  }

  init(initialAssociation: String, observations: Int = 0, states: [String] = [], offsets: [Double] = [0.0], created: Date, duration: Double? = nil, closed: Bool? = nil, updated: Date? = nil, weekdays: Bool? = nil, weekends: Bool? = nil, id: String? = nil) {
    self.id = id ?? UUID().uuidString
    self.initialAssociation = initialAssociation
    self.states = states
    self.offsets = offsets
    self.observations = observations
    self.duration = duration ?? 0.0
    self.closed = closed ?? false
    self.updated = updated ?? created
    self.created = created

    /*
      Weekends and weekdays are set to true
      whenever a cycles has been _started_ in that
      particular part of the week.
    */
    self.weekdays = weekdays ?? false
    self.weekends = weekends ?? false
    if [1,7].contains(Calendar.current.component(.weekday, from: created)) {
      self.weekends = true
    } else {
      self.weekdays = true
    }
  }
  
  func insert(state: String, updated: Date, duration: Double? = nil) {
    self.updated = updated
    self.states.append(state)
    self.duration = self.updated.timeIntervalSince(self.created)
    self.offsets.append(self.duration - (self.offsets.last ?? 0.0))
  }
}

// MARK: Hashable
internal func == (lhs: Cycle, rhs: Cycle) -> Bool {
  return lhs.id == rhs.id }
internal func != (lhs: Cycle, rhs: Cycle) -> Bool {
  return !(lhs.id == rhs.id)
}

