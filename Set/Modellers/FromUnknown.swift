import Foundation
import Sketches

extension SetSDK {

  func roundTimeUpToWhole(_ time: Date, minutes: Int = 15) -> Date {
    // This section just makes the api always give back whole 5 minute dates
    // I needed to do this, or the minor variations between a prediction now and another one 10 seconds from now, may make the predicted exit data move around a bit
    // find nearest whole minute
    let calendar = Calendar.current
    let round2sixty = 60 - calendar.component(.second, from: time) % 60
    let finalDate = calendar.date(byAdding: .second, value: round2sixty, to: time)!
    let round2fifteen = minutes - calendar.component(.minute, from: finalDate) % minutes
    return calendar.date(byAdding: .minute, value: round2fifteen, to: finalDate)!
  }

  func nextFromUnknown(leftId: String, time: Date, knownEndTime: Bool = false) -> FromUnknownPrediction? {
    if let next = allNextFromUnknown(leftId: leftId, time: time, knownEndTime: knownEndTime), next.count > 0 {
      return next[0]
    }
    return nil
  }

  func allNextFromUnknown(leftId: String, time: Date, knownEndTime: Bool = false) -> [FromUnknownPrediction]? {
    // Make sure we are talking about a known place
    if let place = placesSketch.find(byId: leftId) {
      // if we are certain about the end-time, just use it as such
      var time = time
      // if we aren't certain about the time, act on whole minutes (nicer, consistant output)
      if knownEndTime == false {
        time = roundTimeUpToWhole(time)
      }
      // Grab the neighborhood of the current location
      let neighborhood = placesSketch.getKNN(8, toPoint: place.median, limitBy: 100000).filter{$0.id != leftId && $0.count > 10 }
      // count all observed transitions
      var allTransitionsCount = 0
      // collect each distinct inbound probability
      var targets = [(String, Double, Double)]()

      // for each neighbor in the neighborhood, find out where it usually goes
      for neighbor in neighborhood {
        // find all inbound trips to that neighbor
        for transition in transitionsSketch.queryFrom(leftId: neighbor.id) {
          if transition.rightId != leftId {
            allTransitionsCount += transition.count
            let result = (transition.rightId, Double(transition.count), transition.between)
            if result.2 < DBL_MAX {
              if let idx = targets.index(where: { $0.0 == result.0 }) {
                targets[idx].1 += result.1
                targets[idx].2 = min(targets[idx].2, result.2)
              } else {
                targets.append(result)
              }
            }
          }
        }
      }


      // each step forward
      let interval: TimeInterval = 15.0 * 60.0 // 15 minutes
      // we'll search forward in time to find the right exit time from the known location
      var searchSpace: TimeInterval = 3600.0 * 18 // 18 hours
      // Unless we know the end-time, in which case just search the first window
      if knownEndTime {
        searchSpace = interval // 15 minutes
      }
      // the max time we'll search
      let top = time.addingTimeInterval(searchSpace)
      // get the total mass we've seen
      let totalMass = placesSketch.places.reduce(0) { $0.0 + $0.1.mass }
      // get the first time we'll evaluate
      var X = time.addingTimeInterval(interval)
      // count up all probability we've seen so far
      var totalProb = 0.0
      // a container to aggregate results
      var results = [(id: String, rawProb: Double, timeProb: Double, finalTime: Date, between: TimeInterval, sortProb: Double)]()
      // start looping forward in time. if we know the end-time, this will only fire once
      while X <= top {
        // this is the temporal probability of staying at the current place at time X
        let stayProbability = stayingProbability(byAssociation: leftId, atTime: X)
        // now loop through each possible target, and find its probability at time X
        for target in targets {
          // transition probability is this-observed / total-observed
          let transProb = target.1 / Double(allTransitionsCount)

          // this is tempor probability of the target at time X
          let checkinProb = checkinProbability(byAssociation: target.0, atTime: X)

          // get our mass ratio
          var massRatio = 0.0
          if let place = placesSketch.find(byId: target.0) {
            massRatio = place.mass / totalMass
          }
          // if mass isn't teeny and temporal probabilyt of new place is higher than staying
          if massRatio > 0.05 && checkinProb > stayProbability {
            // our raw probability will just be transitions weighted by mass
            let prob = ((transProb + massRatio) / 2.0)
            // our time probability is the diff between going and staying
            let timeProb = checkinProb - stayProbability
            // we create a time penalty, since we don't want encourage long times
            var timePenalty = 1.0 - (X.timeIntervalSince(time) / (3600.0 * 24))
            // we have a hard cap of 12 hours, and then the penalty is 100%
            if X.timeIntervalSince(time) / 3600.0 > 12 { timePenalty = 0.0 }
            // sort prob allows a target to differ over time. raw prob will be the same always, so we add its timeProb which will go up and down. we then penalize for very long times
            let sortProb = (prob + timeProb) * timePenalty
            // create our new Result tuple
            let newResult = (id: target.0,
                             rawProb: prob,
                             timeProb: timeProb,
                             finalTime: X,
                             between: target.2, // avg time spent in transition
                             sortProb: sortProb
                            )
            // if we have a best prediction for this target, update it or throw out
            if let idx = results.index(where: { $0.id == newResult.id }) {
              // we use the weighted sortProb to pick the winner (see above)
              if results[idx].sortProb < newResult.sortProb {
                results[idx] = newResult
              }
            } else {
              results.append(newResult)
            }
          }
        }
        // go to the next step
        X = X.addingTimeInterval(interval)
      }
      // filter all results for non-0
      // sort by our sorting probabilty
      results = results
        .filter{ $0.rawProb > 0.0 }
        .sorted(by: { $0.0.sortProb > $0.1.sortProb })
      totalProb += results.reduce(0) { $0.0 + $0.1.sortProb }
      // tempted to try sortProb / totalProb for the final probability, but need to test
      let finalResults = results.map { maxTarget in
                FromUnknownPrediction(leftId: leftId,
                                     rightId: maxTarget.id,
                                     arrival: SetTimePrediction(
                                      maxTarget.finalTime.addingTimeInterval(maxTarget.between),
                                      confidence: maxTarget.timeProb),
                                     probability: maxTarget.rawProb)
      }
      return finalResults
    }

    return nil
  }
  
}
