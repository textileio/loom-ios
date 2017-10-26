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

  /// Spin up a new Cyles manager
  ///
  /// - Parameters:
  ///   - initialAssociation: an optional known start/end state Id. This can be set later, but until it is set, no new cycles will be recorded.
  ///   - cycles: any known cycles
  init(id: String = UUID().uuidString, initialAssociation: String? = nil, cycles: Set<Cycle> = []) {
    self.id = id
    self.initialAssociation = initialAssociation
    self.cycles = cycles
  }

  /// Updates Cycle's knowledge of which state is the start and end state for every cycle. It wont delete previously completed cyles from a different start end, but it will drop the partial cycle if it doesn't start from the right place.
  ///
  /// - Parameter initialAssociation: The new start/end state ID
  /// - Returns: A SketchUpdate
  func setInitialAssociation(initialAssociation: String? = nil) -> SketchUpdate<Cycle> {
    guard self.initialAssociation != initialAssociation else {
      return SketchUpdate<Cycle>()
    }
    var update = SketchUpdate<Cycle>()
    // Drop any incomplete cycle IF it didn't start from the correct place
    if let incomplete = getIncomplete(), incomplete.initialAssociation != initialAssociation {
      cycles.remove(incomplete)
      update.removed.insert(incomplete)
    }
    self.initialAssociation = initialAssociation
    return update.distinct()
  }

  /// Starts a new partial cycle from the initialAssociation
  ///
  /// - Parameter input: The initial TripSummary out of initialAssociation
  /// - Returns: A SketchUpdate
  internal func startFromInitialAssociation(_ input: TripSummary) -> SketchUpdate<Cycle> {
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
    let newCycle: Cycle = Cycle(association: self.id, initialAssociation: initialAssociation, observations: 1, states: [initialAssociation], offsets: [0.0], created: input.dwellEndTimestamp ?? input.rightStart.addingTimeInterval(-1 * input.tripDuration))

    // add our first transition
    newCycle.insert(state: input.rightId, updated: input.rightStart)

    // add it to our cyles
    cycles.insert(newCycle)

    // send it off as an addition
    update.added.insert(newCycle)
    return update.distinct()
  }

  func add(_ input: TripSummary) -> SketchUpdate<Cycle> {
    let results = _add(input)
    if self.id == "work-cycles-sketch" {
      print("")
      print("EERO")
      for c in cycles {
        let symbol = c.closed ? " " : "*"
        print(c.observations, symbol, c.duration, c.sequenceId)
      }
    }
    return results
  }
  /// The Sketch Add method
  ///
  /// - Parameter input: The latest Transition
  /// - Returns: A SketchUpdate
  func _add(_ input: TripSummary) -> SketchUpdate<Cycle> {
    var update = SketchUpdate<Cycle>()
    guard let initialAssociation = initialAssociation else {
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

      // insert it into our cycle
      incomplete.insert(state: input.rightId, updated: input.rightStart)

      // check if we should close the cycle
      if input.rightId == self.initialAssociation {
        incomplete.closed = true

        // check that it isn't a duplicate cycle
        for cycle in cycles where
          cycle.id != incomplete.id &&
          cycle.states.count == incomplete.states.count &&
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

  /// Merges based on associationId of cluster merges
  ///
  /// - Parameters:
  ///   - primaryId: The ID that will remain the same
  ///   - withId: The ID that will be merged into primaryId
  /// - Returns: A SketchUpdate
  func merge(_ primaryId: String, withId: String) -> SketchUpdate<Cycle> {
    var updatesStaging = [Cycle]()
    // update our global initial state if necessary
    if self.initialAssociation == withId {
      self.initialAssociation = primaryId
    }
    // check first to see if there are any to merge
    for cycle in cycles.filter({ $0.states.contains(withId)}) {
      // go through the transitions and do the replacements
      let updated: [String?] = cycle.states.map({ (state: String) -> String? in
        guard state == withId else { return state }
        return primaryId
      })
      // in case it led to any back to backs, update
      var deduped: [String] = updated.enumerated().flatMap { index, element in
        return index > 0 && updated[index - 1] == element ? nil : element
      }
      // update cases where initial state id changes
      if cycle.initialAssociation == withId {
        cycle.initialAssociation = primaryId
      } else if cycle.initialAssociation == primaryId {
        // in case we had arrived home earlier in the cycle than recognized
        var earlyStop: [String] = []
        stop: for (index, element) in deduped.enumerated() {
          earlyStop.append(element)
          if element == primaryId && index != 0 {
            break stop
          }
        }
        deduped = earlyStop
      }
      cycle.states = deduped
      updatesStaging.append(cycle)
    }

    return combineDuplicateCycles(updatedCycles: updatesStaging)
  }

  /// Removes a state from all cycles
  ///
  /// - Parameter association: The state id to remove
  /// - Returns: A SketchUpdate
  func remove(byAssociation association: String) -> SketchUpdate<Cycle> {
    var updatesStaging = [Cycle]()
    // check first to see if there are any to update
    for cycle in cycles.filter({ $0.states.contains(association)}) {
      // go through the transitions and do the drops
      let removed: [String?] = cycle.states.map({ (state: String) -> String? in
        guard state != association else { return nil }
        return state
      })
      let deduped = removed.enumerated().flatMap { index, element in
        return index > 0 && removed[index - 1] == element ? nil : element
      }

      cycle.states = deduped
      updatesStaging.append(cycle)
    }

    return combineDuplicateCycles(updatedCycles: updatesStaging)

  }

  /// Handles merging two cycles with the same sequences
  ///
  /// - Parameter updatedCycles: an ordered list of potential cycles containing sequential duplicates
  /// - Returns: a SketchUpdate
  func combineDuplicateCycles(updatedCycles: [Cycle]) -> SketchUpdate<Cycle> {
    var update = SketchUpdate<Cycle>()
    var staging = updatedCycles
    // check to see if any of our tidy updated cycles arleady existed
    for (index, cycle) in staging.enumerated() {
      // the cycle has just been reduced to a non-start
      if cycle.states.count == 2 && cycle.initialAssociation == cycle.states.first && cycle.initialAssociation == cycle.states.last {
        update.removed.insert(cycle)
        staging.remove(at: index)
      }
      // if it existed, updated the counts of the existing and drop the current
      else if let existing = cycles.filter({ $0.sequenceId == cycle.sequenceId && $0.id != cycle.id }).first {
        existing.offsets = cycle.offsets
        existing.observations += cycle.observations
        existing.closed = true ? cycle.closed == true : existing.closed
        existing.updated = [existing.updated, cycle.updated].max() ?? existing.updated
        existing.weekends = cycle.weekends ? cycle.weekends == true : existing.weekends
        existing.weekdays = cycle.weekdays ? cycle.weekdays == true : existing.weekdays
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

  /// Returns the partial cycle currently being built
  ///
  /// - Parameter endingWith: Optional(String) ensures that the rightMostId of the incomplete cycle matches an externally known state.
  /// - Returns: Optional(cycle)
  func getIncomplete(endingWith ending: String? = nil) -> Cycle? {
    guard let incomplete = cycles.filter({ $0.closed == false }).first, incomplete.initialAssociation == self.initialAssociation else { return nil }
    if let ending = ending {
      if incomplete.rightMostId == ending {
        return incomplete
      }
      return nil
    }
    return incomplete
  }

  /// Finds all cycles that contain a known state
  ///
  /// - Parameter association: A known state ID
  /// - Returns: An array of Cycle
  func find(byAssociation association: String) -> [Cycle] {
    return cycles.filter{ $0.states.contains(association) }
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

