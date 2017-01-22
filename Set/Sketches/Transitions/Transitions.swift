import Foundation
import Sketches

/// Used for the argument type of Transitions.add()
public struct TransitionsInput {
  public let leftId: String
  public let rightId: String
  public init(leftId: String, rightId: String) {
    self.leftId = leftId
    self.rightId = rightId
  }
}

/// Transitions is a set of Transitions from any Id -> Id pair
/// Examples include PlaceId -> PlaceId, StateId -> StateId, PlaceId->ActivityId, etc
/// Transitions are Directional. A -> B does not equal B -> A
public class Transitions: Sketch {
  
  /// String identifier
  public var id: String
  /// Set collection of current bins
  public var transitions: Set<Transition>
  /// Int count of all observed transitions
  public var count: Int
  /// For Hashable
  public var hashValue: Int {
    return id.hashValue
  }
  
  /**
   Initializes a new collection of Transitions.
   
   - Parameters:
   - id: Optional identifier
   
   - Returns: A collection of bins.
   */
  public init (transitions: Set<Transition> = [], id: String = UUID().uuidString) {
    self.id = id
    self.transitions = transitions
    self.count = transitions.reduce(0) { $0 + $1.count }
  }
  
  /**
   Creates a predictable ID based on the lefthand:righthand id values
   
   - Parameters:
   - leftId: String ID
   - rightId: String ID
   
   - Returns: A string ID based on the two IDs
   */
  private func generateId(leftId: String, rightId: String) -> String {
    return leftId + "->" + rightId
  }
  
  /**
   Gets a stored transition if it exists, else null
   
   - Parameters:
   - leftId: String ID
   - rightId: String ID
   
   - Returns: A Transition or nil
   */
  public func getTransition(leftId: String, rightId: String) -> Transition? {
    let customId = generateId(leftId: leftId, rightId: rightId)
    let assoc = Transition(leftId: leftId, rightId: rightId, parentId: self.id, id: customId)
    if let idx = transitions.index(of: assoc) {
      return transitions[idx]
    }
    return nil
  }
  
  /**
   Visitation count from state.
   
   - Parameters:
   - leftId: The string ID to count visitations from.
   */
  public func visitationFrom( leftId: String ) -> Int {
    var result = 0
    for transition in transitions.filter({ $0.leftId == leftId }) {
      result += transition.count
    }
    return result
  }
  
  /**
   Visitation count from state.
   
   - Parameters:
   - leftId: The string ID to count visitations from.
   */
  public func queryFrom( leftId: String ) -> Array<Transition> {
    return transitions.filter{ $0.leftId == leftId }
  }
  
  /**
   Visitation count to state.
   
   - Parameters:
   - rightId: The string ID to count visitations to.
   */
  public func visitationTo( rightId: String ) -> Int {
    var result = 0
    for transition in transitions.filter({ $0.rightId == rightId }) {
      result += transition.count
    }
    return result
  }
  
  
  
  /**
   Adds a transition
   
   - Parameters:
   - input: A new TransitionsInput containing a lefthand Id and a righthand Id
   
   - Returns:
   */
  public func add(_ input: TransitionsInput) -> SketchUpdate<Transition> {
    var update = SketchUpdate<Transition>()
    let customId = generateId(leftId: input.leftId, rightId: input.rightId)
    let assoc = Transition(leftId: input.leftId, rightId: input.rightId, parentId: self.id, id: customId)
    if let idx = transitions.index(of: assoc) {
      transitions[idx].count += 1
      update.changed.insert(transitions[idx])
    } else {
      transitions.insert(assoc)
      update.added = assoc
    }
    count += 1
    return update.distinct()
  }
  
  /**
   Adds a transition
   
   - Parameters:
   - idA: the target state Id to merge into
   - idB: the state Id that will be merged into idA
   
   - Returns:
   */
  public func merge(_ stateA: String, with stateB: String) -> SketchUpdate<Transition> {
    var update = SketchUpdate<Transition>()
    // remove self-to-self matches
    let selfself = transitions.filter { transition in
      transition.contains(anyId: stateA) && transition.contains(anyId: stateB)
    }
    selfself.forEach { transition in
      count -= transition.count // these were false transitions, remove them from the count
      transitions.remove(transition)
      update.removed.insert(transition)
    }
    // update any lefthand merges
    let leftmatch = transitions.filter { transition in
      transition.leftId == stateB
    }
    leftmatch.forEach { transition in
      let customId = generateId(leftId: stateA, rightId: transition.rightId)
      let check = Transition(leftId: stateA,
                             rightId: transition.rightId,
                             parentId: self.id,
                             id: customId)
      check.count = transition.count
      
      if let idx = transitions.index(of: check) {
        //merge(
        transitions[idx].count += transition.count
        update.changed.insert(transitions[idx])
        update.merged = [(transitions[idx], transition)]
      } else {
        transitions.insert(check)
        update.added = check
        update.merged = [(check, transition)]
      }
      transitions.remove(transition)
      update.removed.insert(transition)
    }
    // update any righthand merges
    let rightmatch = transitions.filter { transition in
      transition.rightId == stateB
    }
    rightmatch.forEach { transition in
      let customId = generateId(leftId: transition.leftId, rightId: stateA)
      let check = Transition(leftId: transition.leftId, rightId: stateA, parentId: self.id, id: customId)
      check.count = transition.count
      
      if let idx = transitions.index(of: check) {
        transitions[idx].count += check.count
        update.merged = [(transitions[idx], transition)]
      } else {
        transitions.insert(check)
        update.added = check
        update.merged = [(check, transition)]
      }
      transitions.remove(transition)
      update.removed.insert(transition)
    }
    return update.distinct()
  }
}

// MARK: Hashable

/// Hashable: Equal operator
public func == (lhs: Transitions, rhs: Transitions) -> Bool {
  return lhs.id == rhs.id
}

/// Hashable: Not-equal operator
public func != (lhs: Transitions, rhs: Transitions) -> Bool {
  return !(lhs.id == rhs.id)
}
