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

  /// The Sketch Add method
  ///
  /// - Parameter input: The latest Transition
  /// - Returns: A SketchUpdate
  func add(_ input: TripSummary) -> SketchUpdate<Cycle> {
    var update = SketchUpdate<Cycle>()
    guard let initialAssociation = initialAssociation, input.leftId != input.rightId else {
      return update.distinct()
    }

    // check to see if input starts from our initialAssociation
    if input.leftId == initialAssociation {
      return startFromInitialAssociation(input)
    }

    // check to see if we have a working cycle to continue
    if let incomplete = getIncomplete() {
      guard incomplete.rightMostId != input.rightId else {
        // indicates we missed a step, but don't want to throw out the whole cycle (allows a bandaid...)
        // with a lot more date, we should evaluate if this guard should remain or just be removed
        return update.distinct()
      }

      guard
        // check that we are linking transitions correctly
        incomplete.rightMostId == input.leftId,
        // check that our cycle isn't too long to matter. 1.5 days max out of date
        input.rightStart.timeIntervalSince(incomplete.created) < 86400 * 2
      else {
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
            cycle.weekends = true ? incomplete.weekends : cycle.weekends
            cycle.weekdays = true ? incomplete.weekdays : cycle.weekdays
            cycle.updated = incomplete.updated
            cycles.update(with: cycle)
            cycles.remove(incomplete)
            update.changed.insert(cycle)
            update.merged.insert((updated: cycle, removed: incomplete), at: 0)
            update.removed.insert(incomplete)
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
      var newStates = cycle.states
      var newOffsets = cycle.offsets

      // go through the transitions and do the replacements
      newStates = newStates.flatMap { $0 == withId ? primaryId : $0 }

      // see if the new Id led to any duplicate states in a row
      let duplicates: [Int] = newStates.enumerated().flatMap{ $0.0 > 0 && newStates[$0.0 - 1] == $0.1 ? $0.0 : nil }

      newStates = newStates.enumerated().flatMap { duplicates.contains($0.0) ? nil : $0.1 }
      newOffsets = newOffsets.enumerated().flatMap { duplicates.contains($0.0) ? nil : $0.1 }

      // update cases where initial state id changes
      if cycle.initialAssociation == withId {
        cycle.initialAssociation = primaryId
      } else if cycle.initialAssociation == primaryId {
        // in case we had arrived home earlier in the cycle than recognized
        var earlyStop = 0
        findStop: for (index, element) in newStates.enumerated() {
          earlyStop = index
          if element == primaryId && index > 0 {
            break findStop
          }
        }
        newStates = newStates.enumerated().flatMap { $0.0 <= earlyStop ? $0.1 : nil }
        newOffsets = newOffsets.enumerated().flatMap { $0.0 <= earlyStop ? $0.1 : nil }
      }

      // update our values
      cycle.states = newStates
      cycle.offsets = newOffsets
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

      var newStates = cycle.states
      var newOffsets = cycle.offsets
      /// which indices do we want to drop
      let droppers: [Int] = newStates.enumerated().flatMap{ $0.1 == association ? $0.0 : nil }

      newStates = newStates.enumerated().flatMap { droppers.contains($0.0) ? nil : $0.1 }
      newOffsets = newOffsets.enumerated().flatMap { droppers.contains($0.0) ? nil : $0.1 }

      /// which indicies are there duplicate records in a row
      let duplicates: [Int] = newStates.enumerated().flatMap{ $0.0 > 0 && newStates[$0.0 - 1] == $0.1 ? $0.0 : nil }

      cycle.states = newStates.enumerated().flatMap { duplicates.contains($0.0) ? nil : $0.1 }
      cycle.offsets = newOffsets.enumerated().flatMap { duplicates.contains($0.0) ? nil : $0.1 }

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
        let mostRecentCycle: Cycle = [cycle, existing].max(by: {$0.updated < $1.updated}) ?? cycle
        existing.offsets = mostRecentCycle.offsets
        existing.observations += cycle.observations
        existing.closed = true ? cycle.closed == true : existing.closed
        existing.updated = mostRecentCycle.updated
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

  /// Returns the most recently updated cycle (complete or incomplete)
  ///
  /// - Returns: A Cycle (optional)
  func getLatest() -> Cycle? {
    return cycles.max(by: { $0.updated < $1.updated })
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

