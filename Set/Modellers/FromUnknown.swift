import Foundation
import Sketches

struct FromUnknown {
  private var places: Places
  private var checkins: Occurrences // same type as Occurrences, but should be the CheckIn histogram sketch
  private var occurrences: Occurrences
  private var transitions: Transitions
  private var durations: Durations

  init(places: Places, occurrences: Occurrences, checkins: Occurrences, transitions: Transitions, durations: Durations) {
    self.places = places
    self.occurrences = occurrences
    self.checkins = checkins
    self.transitions = transitions
    self.durations = durations
  }

  func next(leftId: String, time: Date) -> FromUnknownPrediction? {
    if let place = places.find(byId: leftId) {
      /* This should also be filtered by some max distance */
      let neighborhood = places.getKNN(10, toPoint: place.median, limitBy: 100000).filter{$0.id != leftId}
      // count all observed transitions
      var allTransitionsCount = 0
      // collect each distinct inbound probability
      var transitionProbabilities = [Double]()
      // track the id they are associated with
      var transitionIds = [String]()
      // scan through each neighbor
      for neighbor in neighborhood {
        // find all inbound trips to that neighbor
        for transition in transitions.queryFrom(leftId: neighbor.id) {
          if transition.rightId != leftId {
            allTransitionsCount += transition.count
            transitionProbabilities.append(Double(transition.count))
            // we only care about the Id of the right side (inbound)
            transitionIds.append(transition.rightId)
          }
        }
      }
      // put transitions back together with probabilities
      let tops = zip(transitionIds, transitionProbabilities)
      var targets: [(String, Double)] = []

      // group by ID and sum probability (to be divided later by allTransitionsCount
      Set(tops.map { $0.0 }).forEach { trans in targets += [(trans, tops.filter { $0.0 == trans }.reduce(0) { $0 + Double($1.1) })] }
      /* Below is how we should further refine the prediction based on exactly the time now */

      // convert our date to the checkin Histogram x value
      let X = checkins.valueOf(time) + (20*60) // add 20 minutes
      /* TODO: we should measure how long it would really take to go from current to target and add it to X */

      let searchThreshold = 60 * 60.0 // 1 hour
      var targetWithCheckout = [(id: String, rawProb: Double, timeProb: Double, x: Double)]()
      for target in targets {
        // make sure we've ever seen them this time of day at all
        if let occ = occurrences.find(byAssociation: target.0) {
          if X < occ.domainMax && occ.domainMin < X {
            // then find out what the odds of checkin are by now
            if let checkin = checkins.find(byAssociation: target.0) {
              let prob = checkin.cdf(X)
              targetWithCheckout.append((id: target.0, rawProb: target.1, timeProb: prob, x: X))
            }
          } else if X < occ.domainMin {
            if let checkin = checkins.find(byAssociation: target.0) {
              let targetTime = occ.domainMin + 60.0 * 15 //adds 15m
              let prob = checkin.cdf(targetTime)
              targetWithCheckout.append((id: target.0, rawProb: target.1, timeProb: prob, x: targetTime))
            }
          }
        }
        //
        //        // get the CheckIn histogram for our target
        //        nestedIf: if let histogram = checkins.find(byAssociation: target.0) {
        //          // ignore places we have never seen around this time
        //          if histogram.domainMax < X - searchThreshold {
        //            break nestedIf
        //          } else if histogram.domainMin > X + searchThreshold {
        //            break nestedIf
        //          }
        //          if histogram.domainMax < X {
        //            // if domain is less than X, hist probability=100%
        //            targetWithCheckout.append((id: target.0, rawProb: target.1, timeProb: 1.0, x: X))
        //          } else if histogram.domainMin > X {
        //            // means the domain is small, so just grab the midpoint
        //            let m = histogram.median ?? (histogram.domainMax - histogram.domainMin) / 2 + histogram.domainMin
        //            let timeProb = histogram.cdf(m)
        //            targetWithCheckout.append((id: target.0, rawProb: target.1, timeProb: timeProb, x: m))
        //          } else {
        //            // if X falls in the range, get the real CDF at X
        //            let timeProb = histogram.cdf(X)
        //            targetWithCheckout.append((id: target.0, rawProb: target.1, timeProb: timeProb, x: X))
        //          }
        //
        //        }
      }
      let finalObservedTransitions = max(targetWithCheckout.reduce(0) { $0 + $1.1 }, 0.01)
      let maxInbound = targetWithCheckout.max { $0.rawProb * $0.timeProb / finalObservedTransitions < $1.rawProb * $1.timeProb / finalObservedTransitions }
      /* TODO: We should actually look for Ties within the set
       and then smartly choose a winner. An easy first guess is
       pick the winner that is closest to the current now (X)
       */
      // The Date predictions will often be pretty bad (just 20 minutes more than current) since we have
      // no idea how long the person will actually stay in the current State
      if let maxInbound = maxInbound {
        //        print("Prediction:", maxInbound.id, "| date", checkins.valueTo(maxInbound.x, date: time), "| probability:", maxInbound.rawProb * maxInbound.timeProb / finalObservedTransitions, "| currently", time)
        return FromUnknownPrediction(leftId: leftId,
                                     rightId: maxInbound.id,
                                     arrival: SetTimePrediction(checkins.valueTo(maxInbound.x, date: time), confidence: 0.0),
                                     probability: maxInbound.rawProb * maxInbound.timeProb / finalObservedTransitions)
      } else {
        return nil
      }
    }
    
    return nil
  }
  
}
