import Foundation

internal final class Cycles: Sketch {

  /// String identifier
  var id: String

  /// String identifier of Start/End place id
  var initialAssociation: String?

  /// For Hashable
  var hashValue: Int {
    return id.hashValue
  }

  /// Collection of Label
  var cycles: Set<Cycle>

  init(initialAssociation: String? = nil, cycles: Set<Cycle> = []) {
    self.id = UUID().uuidString
    self.initialAssociation = initialAssociation
    self.cycles = cycles
  }

  func setInitialAssociation(initialAssociation: String? = nil) -> SketchUpdate<Cycle> {
    self.initialAssociation = initialAssociation

    var update = SketchUpdate<Cycle>()
    // Drop any incomplete cycle
    if let incomplete = getIncomplete() {
      cycles.remove(incomplete)
      update.removed.insert(incomplete)
    }
    return update.distinct()
  }

  internal func startFromInitialAssociation(_ input: Transition) -> SketchUpdate<Cycle> {
    var update = SketchUpdate<Cycle>()
    guard let initialAssociation = initialAssociation else {
      return update
    }
    // Drop any incomplete cycle
    if let incomplete = getIncomplete() {
      cycles.remove(incomplete)
      update.removed.insert(incomplete)
    }

    // Create a new incomplete transition to work from
    let transition = OrderedTransition(transitionId: input.id, position: 0)
    let newCycle = Cycle(initialAssociation: initialAssociation, observations: 1, transitions: [transition])

    // add it to our cyles
    cycles.insert(newCycle)

    // send it off as an addition
    update.added.insert(newCycle)
    return update.distinct()
  }

  func add(_ input: Transition) -> SketchUpdate<Cycle> {
    var update = SketchUpdate<Cycle>()
    guard let initialAssociation = initialAssociation else {
      return update
    }
    // check to see if input starts from our initialAssociation
    if input.leftId == initialAssociation {
      return startFromInitialAssociation(input)
    }

    // check to see if we have a working cycle to continue
    if let incomplete = getIncomplete() {

      guard incomplete.rightMostId == input.leftId else {
        // if we missed transistions, just drop the cycle
        cycles.remove(incomplete)
        update.removed.insert(incomplete)
        return update.distinct()
      }
      
      incomplete.insert(input)

      // check if we should close the cycle
      if input.rightId == self.initialAssociation {
        incomplete.closed = true

        // check that it isn't a duplicate cycle
        for cycle in cycles where
          cycle.id != incomplete.id &&
          cycle.transitions.count == incomplete.transitions.count &&
          cycle.sequenceId == incomplete.sequenceId {
            // it is a duplicate, so remove it, and increment the count on the existing
            cycle.observations += 1
            cycle.updated = incomplete.updated
            cycles.update(with: cycle)
            cycles.remove(incomplete)
            update.changed.insert(cycle)
            update.merged.insert((updated: cycle, removed: incomplete), at: 0)
            return update.distinct()
        }
      }

      cycles.update(with: incomplete)
      update.changed.insert(incomplete)
    }
    return update.distinct()
  }

  func merge(_ primaryId: String, withId: String) -> SketchUpdate<Cycle> {
    var update = SketchUpdate<Cycle>()
    for cycle in cycles.filter({ $0.transitions.map{$0.transitionId}.contains(withId)}) {
      // TODO
    }
    return update.distinct()
  }

  func remove(byAssociation association: String) -> SketchUpdate<Cycle> {
    var update = SketchUpdate<Cycle>()
    return update.distinct()
  }

  func getIncomplete() -> Cycle? {
    return cycles.filter({ $0.closed == false }).first
  }

  func find(byAssociation association: String) -> [Cycle] {
    return cycles.filter{ $0.transitions.map{ $0.transitionId }.contains(association) }
  }
}

// MARK: Hashable

/// Hashable: Equal operator
func == (lhs: Cycles, rhs: Cycles) -> Bool {
  return lhs.id == rhs.id
}

/// Hashable: Not-equal operator
func != (lhs: Cycles, rhs: Cycles) -> Bool {
  return !(lhs.id == rhs.id)
}

