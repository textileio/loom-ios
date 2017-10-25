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
  init(initialAssociation: String? = nil, cycles: Set<Cycle> = []) {
    self.id = UUID().uuidString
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
    let newCycle: Cycle = Cycle(initialAssociation: initialAssociation, observations: 1, states: [initialAssociation], created: input.dwellEndTimestamp ?? input.rightStart.addingTimeInterval(-1 * input.tripDuration))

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
        guard state == association else { return nil }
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
      // if it existed, updated the counts of the existing and drop the current
      if let existing = cycles.filter({ $0.sequenceId == cycle.sequenceId && $0.id != cycle.id }).first {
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

extension Cycles {

  /// Returns a state ID of the next most likely state when currently on a partial cycle.
  ///
  /// - Parameter from: An Optional(from: String) of a known external state that the partial cycle should currently be stopped at. E.g. ending = "A" would allow a partial cycle of "home->X->A" but would return nil if the partial cycle was "home->X->A->B".
  /// - Returns: A tuple of the predicted next state, stateId: String, and the likelihood (0.0->1.0) that this is the next state.
  func getNext(fromState from: String? = nil) -> (stateId: String, likelihood: Double)? {
    guard let allNext = getAllNext(fromState: from), let next = allNext.states.first else {return nil}
    return (stateId: next, likelihood: allNext.likelihood)
  }

  /// Returns an ordered array of state Ids that are the remainder of the sequence to get back to initialAssociation
  ///
  /// - Parameter from: An Optional(from: String) of a known external state that the partial cycle should currently be stopped at. E.g. ending = "A" would allow a partial cycle of "home->X->A" but would return nil if the partial cycle was "home->X->A->B".
  /// - Returns: An ordered Array<String> where each element represents the sequential next steps in the cycle
  func getAllNext(fromState from: String? = nil) -> (states: [String], likelihood: Double)? {
    guard let data = predictCycle() else { return nil }
    var rightMost = -1
    for (index, value) in data.predicted.states.enumerated() {
      // "-1" skips the final "home" match or all matches will go to complete cycle
      if index < data.predicted.states.count - 1, data.current.states.contains(value) {
        rightMost = index
      }
    }
    let startIndex = rightMost + 1
    if data.predicted.states.startIndex <= startIndex && startIndex <= data.predicted.states.endIndex {
      return (Array(data.predicted.states[startIndex...]), data.likelihood)
    }
    return nil
  }

  /// Uses the current parital cycle to predict what the final cycle will be based on preveious observations.
  ///
  /// - Parameter ending: An Optional(ending: String) of a known external state that the partial cycle should currently be stopped at. E.g. ending = "A" would allow a partial cycle of "home->X->A" but would return nil if the partial cycle was "home->X->A->B".
  /// - Returns: A tuple of current partial cycle, a predicted final cycle, and a likelihood (0.0 to 1.0) of the predicted cycle being correct. If there is no partial cycle (say, if the user is currently at Home), this will return nil
  func predictCycle(endingWith ending: String? = nil) -> (current: Cycle, predicted: Cycle, likelihood: Double)? {
    guard
      let current = getIncomplete(endingWith: ending),
      current.initialAssociation == self.initialAssociation,
      self.cycles.count > 1 // more than just our incomplete
    else { return nil }

    let total = Double(self.cycles.reduce(0, {$0 + $1.observations}) - 1) // minus our partial

    /*
    This looks at all cycles and just compares how
    much of the sequence overlaps.
    This is forward only, so will miss cases for
    now where your first stop is unknown, but the
    rest starts becoming known.
    */
    let sequenceComparisons: [(Cycle, Int)] = self.cycles.filter {
      $0.id != current.id }.map{ ($0, zip(current.states,  $0.states).enumerated().filter { $1.0 == $1.1 }.count) }

    // first let's see if there are any Exact matches
    let exactPredictions: [Cycle] = sequenceComparisons.filter{ $0.1 == current.states.count }.map { $0.0 }

    if exactPredictions.count > 0 {
      /*
      If there are exacts, let's calculate their P and sort

      Probability is calculated as
      c1 = current cycle
      c2 = compared to cycle

      in these cases, we see that c1 is an exact replica of c2
      up to this point. so,

      p = (c1 state count / c2 state count) *
          (times we've seen c2 / all cycles we've seen)
          /
          (all other cycles we are exact replicas of / all cycles)
      */

      let sortedExacts: [(Cycle, Double)] = exactPredictions.map {c -> (Cycle, Double) in
        let step1: Double = (Double(current.states.count) / Double(c.states.count))
        let step2: Double = (Double(c.observations) / total)
        let step3: Double = (Double(exactPredictions.count) / total)
        let prob: Double = step1 * step2 / step3
        return (c, prob)
      }.sorted(by: {$0.1 > $1.1})

      // finally, let's just return the best one
      if let best = sortedExacts.first {
        return (current: current, predicted: best.0, likelihood: best.1)
      }
    } else {
      /*
        No exact replicas up to this point, so we swtich up our method.
        Here, let's look for known cycles that capture all the
        states we have seen in our working cycle so far, but
        maybe different orders
      */
      let setCounts: [(Cycle, Int, Int)] = sequenceComparisons.map{ (cycle, i) -> (Cycle, Int, Int) in
          var uncommon = current.states
          for id in cycle.states {
            if let ix = uncommon.index(of: id) {
              uncommon.remove(at: ix)
            }
          }
          return (cycle, i, current.states.count - uncommon.count)
      }

      let sorted: [(Cycle, Double)] = setCounts.map {(c, i, u) -> (Cycle, Double) in
        /*
         No exacts, so P is a bit different

         c1 = current cycle
         c2 = compared to cycle

         p = (c1 state count / c2 state count) *
         (shared seen states / c2 state count) *
         (correct sequence states / c2 state count
         (times we've seen c2 / all cycles we've seen)
         /
         (all other cycles we are exact replicas of / all cycles)
         */
        let step0: Double = (Double(current.states.count) / Double(c.states.count))
        let step1: Double = (Double(u - 1) / Double(current.states.count - 1))
        let step2: Double = (Double(i) / Double(c.states.count))
        let step3: Double = (Double(c.observations) / total)
        let prob: Double = step0 * step1 * step2 * step3 / (1.0 / total)
        return (c, prob)
      }.sorted(by: {$0.1 > $1.1})

      // finally, let's just return the best one
      if let best = sorted.first {
        return (current: current, predicted: best.0, likelihood: best.1)
      }
    }
    return nil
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

