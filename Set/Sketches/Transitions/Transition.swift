import Foundation
import RxSwift
import RxCocoa

/// A Transition of any two object's by unique ID
open class Transition: Hashable {
  /// String identifier
  public var id: String
  /// Left identifier
  public var leftId: String
  /// Right identifier
  public var rightId: String
  /// Count of transition occurrences
  public var count: Int
  /// A unique id to reference the Bin's parent Histogram
  public var parentId: String = ""
  /// For Hashable
  public var hashValue: Int {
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
  public init(leftId: String, rightId: String, parentId: String, id: String? = nil) {
    self.id = id ?? UUID().uuidString
    self.leftId = leftId
    self.rightId = rightId
    self.parentId = parentId
    self.count = 1
  }
  
  public func contains(anyId: String) -> Bool {
    if leftId == anyId || rightId == anyId {
      return true
    }
    return false
  }
}

// MARK: Hashable
public func == (lhs: Transition, rhs: Transition) -> Bool {
  return lhs.id == rhs.id }
public func != (lhs: Transition, rhs: Transition) -> Bool {
  return !(lhs.id == rhs.id)
}
