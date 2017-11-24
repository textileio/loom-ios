import Foundation

/// A Transition of any two object's by unique ID
internal final class Transition: Sketchable, Codable {
  /// String identifier
  var id: String
  /// Left identifier
  var leftId: String
  /// Right identifier
  var rightId: String
  /// Value of the transition, can be used for whatever
  var value: Double?
  // Tracks any discrete value on the transition. initially tracking mean time between the two states (transit time)
  var between: TimeInterval
  /// Count of transition occurrences
  var count: Int
  /// A unique id to reference the Bin's parent Histogram
  var parentId: String
  /// Creation time
  var created: Date
  /// last time the Transition was updated
  var lastObserved: Date
  /// For Hashable
  var hashValue: Int {
    return id.hashValue
  }

  /**
   Initializes a new Transition.
   
   - Parameters:
   - leftId: String ID of left object
   - rightId: String ID of right object
   - parentId: Optional identifier of parent
   - id: Optional identifier
   
   - Returns: A bin.
   */
  init(leftId: String, rightId: String, value: Double? = nil, between: TimeInterval = 0.0, count: Int = 1, created: Date = now, lastObserved: Date, parentId: String, id: String? = nil) {
    self.id = id ?? UUID().uuidString
    self.leftId = leftId
    self.rightId = rightId
    self.value = value
    self.between = between
    self.parentId = parentId
    self.count = count
    self.lastObserved = lastObserved
    self.created = created
  }
  
  func contains(anyId: String) -> Bool {
    if leftId == anyId || rightId == anyId {
      return true
    }
    return false
  }
}

// MARK: Hashable
internal func == (lhs: Transition, rhs: Transition) -> Bool {
  return lhs.id == rhs.id }
internal func != (lhs: Transition, rhs: Transition) -> Bool {
  return !(lhs.id == rhs.id)
}
