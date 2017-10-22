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
    guard self.initialAssociation != initialAssociation else {
      return SketchUpdate<Cycle>()
    }
    self.initialAssociation = initialAssociation

    var update = SketchUpdate<Cycle>()
    // Drop any incomplete cycle IF it didn't start from the correct place
    if let incomplete = getIncomplete(), incomplete.initialAssociation != initialAssociation {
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
    let newCycle: Cycle = Cycle(initialAssociation: initialAssociation, observations: 1, transitions: [input.id])

    // add it to our cyles
    cycles.insert(newCycle)

    // send it off as an addition
    update.added.insert(newCycle)
    return update.distinct()
  }

  func add(_ input: Transition) -> SketchUpdate<Cycle> {
    var update = SketchUpdate<Cycle>()
    guard let initialAssociation = initialAssociation else {
      /*
      if no initialAssociation, we'll hang onto just the single transition
      incase our starting spot becomes our initialAssociation spot on the
      next step.
      This will help us gather the very first cycle after home is detected.
      */

      if let incomplete = getIncomplete() {
        cycles.remove(incomplete)
        update.removed.insert(incomplete)
      }

      // Create a new incomplete transition to work from
      let newCycle = Cycle(initialAssociation: input.leftId, observations: 1, transitions: [input.id])
      // add it to our cyles
      cycles.insert(newCycle)

      return update.distinct()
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
    var updatesStaging = [Cycle]()
    // check first to see if there are any to merge
    for cycle in cycles.filter({ $0.transitions.contains(withId)}) {
      // go through the transitions and do the replacements
      let updated: [String?] = cycle.transitions.map({ (transition: String) -> String? in
        guard transition == withId else { return transition }
        return primaryId
      })
      // in case it led to any back to backs, update
      let deduped = updated.enumerated().flatMap { index, element in
        return index > 0 && updated[index - 1] == element ? nil : element
      }

      cycle.transitions = deduped
      updatesStaging.append(cycle)
    }
    return combineDuplicateCycles(updatedCycles: updatesStaging)
  }

  func remove(byAssociation association: String) -> SketchUpdate<Cycle> {
    var updatesStaging = [Cycle]()
    // check first to see if there are any to update
    for cycle in cycles.filter({ $0.transitions.contains(association)}) {
      // go through the transitions and do the drops
      let removed: [String?] = cycle.transitions.map({ (transition: String) -> String? in
        guard transition == association else { return nil }
        return transition
      })
      let deduped = removed.enumerated().flatMap { index, element in
        return index > 0 && removed[index - 1] == element ? nil : element
      }
      cycle.transitions = deduped
      updatesStaging.append(cycle)
    }

    return combineDuplicateCycles(updatedCycles: updatesStaging)

  }

  /*
  Handles merging two cycles with the same sequences
   */
  func combineDuplicateCycles(updatedCycles: [Cycle]) -> SketchUpdate<Cycle> {
    var update = SketchUpdate<Cycle>()
    var staging = updatedCycles
    // check to see if any of our tidy updated cycles arleady existed
    for (index, cycle) in staging.enumerated() {
      // if it existed, updated the counts of the existing and drop the current
      if let existing = cycles.filter({ $0.sequenceId == cycle.sequenceId }).first {
        existing.observations += cycle.observations
        existing.closed = true ? cycle.closed == true : existing.closed
        existing.updated = [existing.updated, cycle.updated].max() ?? existing.updated
        cycles.update(with: existing)
        update.changed.insert(existing)
        cycles.remove(cycle)
        update.removed.insert(cycle)
        staging.remove(at: index)
      }
    }

    // finally register all our udpates
    for cycle in staging {
      cycles.update(with: cycle)
      update.changed.insert(cycle)
    }
    return update.distinct()

  }

  func getIncomplete() -> Cycle? {
    return cycles.filter({ $0.closed == false }).first
  }

  func find(byAssociation association: String) -> [Cycle] {
    return cycles.filter{ $0.transitions.contains(association) }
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

