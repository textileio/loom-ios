import Foundation

/// Used for the argument type of Transitions.add()
internal struct TransitionsInput {
  let leftId: String
  let rightId: String
  let value: Double
  let between: TimeInterval
  let created: Date
}

/// Transitions is a set of Transitions from any Id -> Id pair
/// Examples include PlaceId -> PlaceId, StateId -> StateId, PlaceId->ActivityId, etc
/// Transitions are Directional. A -> B does not equal B -> A
internal final class Transitions: Sketch {
  typealias T = TransitionsInput
  typealias C = Transition

  /// Optional DAO
  let realmMapper: RealmMapper?
  /// String identifier
  var id: String
  /// Set collection of current bins
  var transitions: Set<Transition> = []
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
  init(realmMapper: RealmMapper? = nil) {
    self.id = UUID().uuidString
    self.realmMapper = realmMapper
    let transitions = realmMapper?.realm.objects(RealmTransition.self)
      .map { Transition(persisted: $0) } ?? []
    self.transitions = Set(transitions)
    self.count = self.transitions.reduce(0) { $0 + $1.count }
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
    let assoc = Transition(leftId: leftId, rightId: rightId, lastObserved: now, parentId: self.id, id: customId)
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
  func visitationCountFrom(leftId: String) -> Int {
    return self.queryFrom(leftId: leftId).reduce(0) { $0 + $1.count }
  }

  /**
   Get transitions from state.
   
   - Parameters:
   - leftId: The string ID to count visitations from.
   */
  func queryFrom(leftId: String) -> [Transition] {
    return transitions.filter { $0.leftId == leftId }
  }

  /**
   Get the rank outbound percentile for a given place

   - Parameters:
   - forPlaceId: The string ID of the place

   - Returns: A Double representing the rank percentile.
   */
  func rankOutboundPercentile(forPlaceId id: String, limitTo top: Int? = nil) -> Double? {
    var groups: [String: Int] = [:]
    for transition in transitions {
      if groups[transition.leftId] == nil {
        groups[transition.leftId] = 0
      }
      groups[transition.leftId]! += transition.count
    }
    guard let targetCount = groups[id] else { return nil }
    var countLower = 0
    for (_, count) in groups where count <= targetCount {
      countLower += 1
    }
    // pins the fraction to a stable denominator
    if let top = top {
      if countLower + top < groups.count {
        return 0.0
      }
      return Double(countLower - (groups.count - top)) / Double(top)
    }
    return Double(countLower) / Double(groups.count)
  }

  /**
   Get the rank inbound percentile for a given place

   - Parameters:
   - forPlaceId: The string ID of the place

   - Returns: A Double representing the rank percentile.
   */
  func rankInboundPercentile(forPlaceId id: String, limitTo top: Int? = nil) -> Double? {
    var groups: [String: Int] = [:]
    for transition in transitions {
      if groups[transition.rightId] == nil {
        groups[transition.rightId] = 0
      }
      groups[transition.rightId]! += transition.count
    }
    guard let targetCount = groups[id] else { return nil }
    var countLower = 0
    for (_, count) in groups where count <= targetCount {
      countLower += 1
    }
    // pins the fraction to a stable denominator
    if let top = top {
      if countLower + top < groups.count {
        return 0.0
      }
      return Double(countLower - (groups.count - top)) / Double(top)
    }
    return Double(countLower) / Double(groups.count)
  }

  /**
   Visitation count to state.
   
   - Parameters:
   - rightId: The string ID to count visitations to.
   */
  func visitationCountTo(rightId: String) -> Int {
    return transitions
      .filter { $0.rightId == rightId }
      .reduce(0) { $0 + $1.count }
  }
  
  /**
   Get transitions to state.
   
   - Parameters:
   - rightId: The string ID to get visitations to.
   */
  func queryTo(rightId: String) -> [Transition] {
    return transitions.filter { $0.rightId == rightId }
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
    let assoc = Transition(leftId: input.leftId, rightId: input.rightId, value: input.value, between: input.between, lastObserved: input.created, parentId: self.id, id: customId)
    if let idx = transitions.index(of: assoc) {
      transitions[idx].between = calculateMeanBetween(transitions[idx], assoc)
      transitions[idx].count += 1
      transitions[idx].value = assoc.value
      transitions[idx].lastObserved = assoc.lastObserved
      update.changed.insert(transitions[idx])
    } else {
      transitions.insert(assoc)
      update.added.insert(assoc)
    }
    self.count += 1

    let distinct = update.distinct()
    realmMapper?.write(distinct)
    return distinct
  }

  /**
   Adds a transition
   
   - Parameters:
   - idA: the target state Id to merge into
   - idB: the state Id that will be merged into idA
   
   - Returns: Transition sketch update
   */
  func merge(_ stateA: String, withId stateB: String) -> SketchUpdate<Transition> {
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
                             lastObserved: transition.lastObserved,
                             parentId: self.id,
                             id: customId)
      check.count = transition.count
      check.between = transition.between

      if let idx = transitions.index(of: check) {
        transitions[idx].between = calculateMeanBetween(transitions[idx], check)
        transitions[idx].count += check.count
        transitions[idx].created = max(check.created, transitions[idx].created)
        transitions[idx].lastObserved = max(check.lastObserved, transitions[idx].lastObserved)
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
      let check = Transition(leftId: transition.leftId, rightId: stateA, lastObserved: transition.lastObserved, parentId: self.id, id: customId)
      check.count = transition.count
      check.between = transition.between
      // TODO: This should be left nil, or we are duplicating samples. 
      // but couldn't make it work without doing this for now
      check.value = transition.value
      if let idx = transitions.index(of: check) {
        transitions[idx].between = calculateMeanBetween(transitions[idx], check)
        transitions[idx].count += check.count
        transitions[idx].created = max(check.created, transitions[idx].created)
        transitions[idx].lastObserved = max(check.lastObserved, transitions[idx].lastObserved)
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

    let distinct = update.distinct()
    realmMapper?.write(distinct)
    return distinct
  }

  func remove(_ state: String) -> SketchUpdate<Transition> {
    var update = SketchUpdate<Transition>()
    transitions
      .filter { $0.leftId == state || $0.rightId == state }
      .forEach { transition in
        if let removed = transitions.remove(transition) {
          self.count -= removed.count
          update.removed.insert(removed)
        }
      }

    realmMapper?.write(update)
    return update
  }

  /**
  Calculate a new mean between value for two Transitions before they merge 
   
   - Parameters:
   - tranition1: the first transition
   - tranition2: the second transition
   
   - Returns: A double of the new between value
  **/
  func calculateMeanBetween(_ tranition1: Transition, _ transition2: Transition) -> TimeInterval {
    // update our mean transit time
    let totalCount = Double(transition2.count + tranition1.count)
    return (tranition1.between * Double(tranition1.count)
      + transition2.between * Double(transition2.count))
      / totalCount
  }

  /**
   Get latest transitions by timestamp

   - Parameters:
   - withDepth: how many transitions to return

   - Returns: Observable transition sketch update
   */
  func getLatest(withDepth depth: Int = 1) -> [Transition] {
    return Array(transitions.sorted(by: { $0.created > $1.created }).prefix(depth))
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
