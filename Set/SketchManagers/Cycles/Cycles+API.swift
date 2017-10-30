import Foundation

extension Cycles {

  /// Returns a state ID of the next most likely state when currently on a partial cycle.
  ///
  /// - Parameter from: An Optional(from: String) of a known external state that the partial cycle should currently be stopped at. E.g. ending = "A" would allow a partial cycle of "home->X->A" but would return nil if the partial cycle was "home->X->A->B".
  /// - Returns: A tuple of the predicted next state, stateId: String, and the likelihood (0.0->1.0) that this is the next state.
  func getNext(fromState from: String? = nil, fromDate date: Date? = nil) -> (stateId: String, offset: Double, likelihood: Double, current: Cycle, predicted: Cycle)? {
    guard let allNext = getAllNext(fromState: from),
          let next = allNext.states.first,
          var offset = allNext.offsets.first else {
      return nil
    }

    // Shift offsets if date is later than last updated
    // this might lead to multiple 0's in some cases...
    if let date = date {
      let timeDelta = date.timeIntervalSince(allNext.current.updated)
      let newOffset = offset - timeDelta
      offset = newOffset > 0.0 ? newOffset : 0.0
    }

    return (stateId: next, offset: offset, likelihood: allNext.likelihood, allNext.current, allNext.predicted)
  }

  /// Returns an ordered array of state Ids that are the remainder of the sequence to get back to initialAssociation
  ///
  /// - Parameter from: An Optional(from: String) of a known external state that the partial cycle should currently be stopped at. E.g. ending = "A" would allow a partial cycle of "home->X->A" but would return nil if the partial cycle was "home->X->A->B".
  /// - Returns: An ordered Array<String> where each element represents the sequential next steps in the cycle
  func getAllNext(fromState from: String? = nil, fromDate date: Date? = nil) -> (states: [String], offsets: [Double], likelihood: Double, current: Cycle, predicted: Cycle)? {
    guard let data = predictCycle() else {
      return nil
    }
    var rightMost = -1
    for (index, value) in data.predicted.states.enumerated() {
      // "-1" skips the final "home" match or all matches will go to complete cycle
      if index < data.predicted.states.count - 1, data.current.states.contains(value) {
        rightMost = index
      }
    }
    let startIndex = rightMost + 1
    if data.predicted.states.startIndex <= startIndex && startIndex <= data.predicted.states.endIndex {
      // remove part of cycle that has already happened
      var offsets = Array(data.predicted.offsets[startIndex...]).map {
        $0 - data.predicted.offsets[startIndex - 1]
      }

      // Shift offsets if date is later than last updated
      // this might lead to multiple 0's in some cases...
      if let date = date {
        let timeDelta = date.timeIntervalSince(data.current.updated)
        var newOffsets: [Double] = []
        for offset in offsets {
          var newOffset = offset - timeDelta
          newOffset = newOffset > 0.0 ? newOffset : 0.0
          newOffsets.append(newOffset)
        }
        offsets = newOffsets
      }

      return (Array(data.predicted.states[startIndex...]), offsets, data.likelihood, data.current, data.predicted)

    }
    return nil
  }

  /// Uses the current parital cycle to predict what the final cycle will be based on previous observations.
  ///
  /// - Parameter ending: An Optional(ending: String) of a known external state that the partial cycle should currently be stopped at. E.g. ending = "A" would allow a partial cycle of "home->X->A" but would return nil if the partial cycle was "home->X->A->B".
  /// - Returns: A tuple of current partial cycle, a predicted final cycle, and a likelihood (0.0 to 1.0) of the predicted cycle being correct. If there is no partial cycle (say, if the user is currently at Home), this will return nil
  func predictCycle(fromState from: String? = nil) -> (current: Cycle, predicted: Cycle, likelihood: Double)? {
    guard let current = getIncomplete(endingWith: from),
          current.initialAssociation == self.initialAssociation,
          self.cycles.count > 1 else { // more than just our incomplete
      return nil
    }

    let total = Double(self.cycles.reduce(0, {$0 + $1.observations}) - 1) // minus our partial

    /*
     This looks at all cycles and just compares how
     much of the sequence overlaps.
     This is forward only, so will miss cases for
     now where your first stop is unknown, but the
     rest starts becoming known.

     does a preliminary filter to only look at cyles that match our
     partial cycle's part-of-week evidence (e.g. weekend or weekday)
     */
    let sequenceComparisons: [(Cycle, Int)] = self.cycles
      .filter {
        $0.id != current.id
          && ((current.weekdays == true
          && $0.weekdays == true)
          || (current.weekends == true && $0.weekends == true))
      }
      .map {
        ($0, zip(current.states, $0.states).enumerated().filter {
          $1.0 == $1.1 }.count
        )
      }

    // first let's see if there are any Exact matches
    let exactPredictions: [Cycle] = sequenceComparisons.filter { $0.1 == current.states.count }.map { $0.0 }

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

      let sortedExacts: [(Cycle, Double)] = exactPredictions.map { c -> (Cycle, Double) in
        let step1: Double = (Double(current.states.count) / Double(c.states.count))
        let step2: Double = (Double(c.observations) / total)
        let step3: Double = (Double(exactPredictions.count) / total)
        let prob: Double = step1 * step2 / step3
        return (c, prob)
      }.sorted(by: { $0.1 > $1.1 })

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
        if best.1 == 0.0 {
          return nil
        }
        return (current: current, predicted: best.0, likelihood: best.1)
      }
    }
    return nil
  }
}
