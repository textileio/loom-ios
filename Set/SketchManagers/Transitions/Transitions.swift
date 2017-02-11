import Foundation
import RxSwift
import Sketches

/// Used for the argument type of Transitions.add()
struct TransitionsInput {
  let leftId: String
  let rightId: String
  let value: Double
  let between: Double
  init(leftId: String, rightId: String, value: Double, between: Double) {
    self.leftId = leftId
    self.rightId = rightId
    self.value = value
    self.between = between
  }
}

/// Transitions is a set of Transitions from any Id -> Id pair
/// Examples include PlaceId -> PlaceId, StateId -> StateId, PlaceId->ActivityId, etc
/// Transitions are Directional. A -> B does not equal B -> A
class Transitions: Sketch {
  /// String identifier
  var id: String
  /// Set collection of current bins
  var transitions: Set<Transition>
  /// Int count of all observed transitions
  var count: Int
  /// For Hashable
  var hashValue: Int {
    return id.hashValue
  }

  /**
   Initializes a new collection of Transitions.
   
   - Parameters:
   - id: Optional identifier
   
   - Returns: A collection of bins.
   */
  init(transitions: Set<Transition> = []) {
    self.id = UUID().uuidString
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
  func getId(leftId: String, rightId: String) -> String {
    return leftId + "->" + rightId
  }

  /**
   Gets a stored transition if it exists, else null
   
   - Parameters:
   - leftId: String ID
   - rightId: String ID
   
   - Returns: A Transition or nil
   */
  func getTransition(leftId: String, rightId: String) -> Transition? {
    let customId = getId(leftId: leftId, rightId: rightId)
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
  func visitationCountFrom(leftId: String ) -> Int {
    return self.queryFrom(leftId: leftId).reduce(0) { $0 + $1.count }
  }

  /**
   Visitation count from state.
   
   - Parameters:
   - leftId: The string ID to count visitations from.
   */
  func queryFrom(leftId: String ) -> [Transition] {
    return transitions.filter{ $0.leftId == leftId }
  }

  /**
   Visitation count to state.
   
   - Parameters:
   - rightId: The string ID to count visitations to.
   */
  func visitationCountTo(rightId: String ) -> Int {
    return transitions
      .filter { $0.rightId == rightId }
      .reduce(0) { $0 + $1.count }
  }
  
  /**
   Visitation to state.
   
   - Parameters:
   - rightId: The string ID to get visitations to.
   */
  func queryTo(rightId: String ) -> [Transition] {
    return transitions.filter{ $0.rightId == rightId }
  }

  /**
   Adds a transition
   
   - Parameters:
   - input: A new TransitionsInput containing a lefthand Id and a righthand Id
   
   - Returns: A transitions sketch update
   */
  func add(_ input: TransitionsInput) -> SketchUpdate<Transition> {
    var update = SketchUpdate<Transition>()
    let customId = getId(leftId: input.leftId, rightId: input.rightId)
    let assoc = Transition(leftId: input.leftId, rightId: input.rightId, value: input.value, parentId: self.id, id: customId)
    if let idx = transitions.index(of: assoc) {
      // tracks the mean between value, not just the last observed value
      var newBetween = input.between
      if let between = transitions[idx].between {
        newBetween = ((between * Double(transitions[idx].count)) + input.between) / Double(transitions[idx].count + 1)
      }
      transitions[idx].count += 1
      transitions[idx].value = input.value
      transitions[idx].between = newBetween
      update.changed.insert(transitions[idx])
    } else {
      transitions.insert(assoc)
      update.added.insert(assoc)
    }
    count += 1
    return update.distinct()
  }

  /**
   Adds a transition
   
   - Parameters:
   - idA: the target state Id to merge into
   - idB: the state Id that will be merged into idA
   
   - Returns: Transition sketch update
   */
  func merge(_ stateA: String, with stateB: String) -> SketchUpdate<Transition> {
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
      let customId = getId(leftId: stateA, rightId: transition.rightId)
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
        update.added.insert(check)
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
      let customId = getId(leftId: transition.leftId, rightId: stateA)
      let check = Transition(leftId: transition.leftId, rightId: stateA, parentId: self.id, id: customId)
      check.count = transition.count
      // TODO: This should be left nil, or we are duplicating samples. 
      // but couldn't make it work without doing this for now
      check.value = transition.value
      
      if let idx = transitions.index(of: check) {
        transitions[idx].count += check.count
        update.merged = [(transitions[idx], transition)]
      } else {
        transitions.insert(check)
        update.added.insert(check)
        update.merged = [(check, transition)]
      }
      transitions.remove(transition)
      update.removed.insert(transition)
    }
    return update.distinct()
  }

  /**
   Adds a transition

   - Parameters:
   - idA: the target state Id to merge into
   - idB: the state Id that will be merged into idA

   - Returns: Observable transition sketch update
   */
  func merge(_ stateA: String, with stateB: String) -> Observable<SketchUpdate<Transition>> {
    return Observable.just(merge(stateA, with: stateB))
  }
}

// MARK: Hashable

/// Hashable: Equal operator
func == (lhs: Transitions, rhs: Transitions) -> Bool {
  return lhs.id == rhs.id
}

/// Hashable: Not-equal operator
func != (lhs: Transitions, rhs: Transitions) -> Bool {
  return !(lhs.id == rhs.id)
}
