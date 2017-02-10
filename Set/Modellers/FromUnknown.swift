import Foundation
import Sketches

/// Used for the return type of Markov.next()
public struct UnknownNext {
  let leftId: String
  let rightId: String
  let duration: Double
  let probability: Double
  let peakRightId: String
  let peakDuration: Double
  let peakProbability: Double
  let normalization: Double
  
  init(leftId: String, rightId: String, duration: Double, probability: Double, normalization: Double, peakRightId: String? = nil, peakDuration: Double? = nil, peakProbability: Double? = nil) {
    self.leftId = leftId
    self.rightId = rightId
    self.duration = duration
    self.probability = probability
    self.peakRightId = peakRightId ?? rightId
    self.peakDuration = peakDuration ?? duration
    self.peakProbability = peakProbability ?? probability
    self.normalization = normalization
  }
}

struct FromUnknown {
  private var places: Places
  private var checkins: Occurrences // same type as Occurrences, but should be the CheckIn histogram sketch
  private var transitions: Transitions
  private var durations: Durations
  
  init(places: Places, checkins: Occurrences, transitions: Transitions, durations: Durations) {
    self.places = places
    self.checkins = checkins
    self.transitions = transitions
    self.durations = durations
  }
  
  func next(leftId: String, time: Date) /* Should return -> MarkovNext */ {
    if let place = places.find(byId: leftId) {
      /* This should also be filtered by some max distance */
      let neighborhood = places.getKNN(10, toPoint: place.median)
      // count all observed transitions
      var allTransitionsCount = 0
      // collect each distinct inbound probability
      var transitionProbabilities = [Double]()
      // track the id they are associated with
      var transitionIds = [String]()
      // scan through each neighbor
      for neighbor in neighborhood {
        // find all inbound trips to that neighbor
        for transition in transitions.queryTo(rightId: neighbor.id) {
          allTransitionsCount += transition.count
          transitionProbabilities.append(Double(transition.count))
          // we only care about the Id of the right side (inbound)
          transitionIds.append(transition.rightId)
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
        // get the CheckIn histogram for our target
        nestedIf: if let histogram = checkins.find(byAssociation: target.0) {
          // ignore places we have never seen around this time
          if histogram.domainMax < X - searchThreshold {
            break nestedIf
          } else if histogram.domainMin > X + searchThreshold {
            break nestedIf
          }
          if histogram.domainMax < X {
            // if domain is less than X, hist probability=100%
            targetWithCheckout.append((id: target.0, rawProb: target.1, timeProb: 1.0, x: X))
          } else if histogram.domainMin > X {
            // means the domain is small, so just grab the midpoint
            let m = histogram.median ?? (histogram.domainMax - histogram.domainMin) / 2 + histogram.domainMin
            let timeProb = histogram.cdf(m)
            targetWithCheckout.append((id: target.0, rawProb: target.1, timeProb: timeProb, x: m))
          } else {
            // if X falls in the range, get the real CDF at X
            let timeProb = histogram.cdf(X)
            targetWithCheckout.append((id: target.0, rawProb: target.1, timeProb: timeProb, x: X))
          }
          
        }
      }
      let finalObservedTransitions = targetWithCheckout.reduce(0) { $0 + $1.1 }
      let maxInbound = targetWithCheckout.max { $0.rawProb * $0.timeProb / finalObservedTransitions < $1.rawProb * $1.timeProb / finalObservedTransitions }
      /* TODO: We should actually look for Ties within the set
         and then smartly choose a winner. An easy first guess is 
         pick the winner that is closest to the current now (X)
      */
      // The Date predictions will often be pretty bad (just 20 minutes more than current) since we have 
      // no idea how long the person will actually stay in the current State
      if let maxInbound = maxInbound {
        print("Prediction:", maxInbound.id, "| date", checkins.valueTo(maxInbound.x, date: time), "| probability:", maxInbound.rawProb * maxInbound.timeProb / finalObservedTransitions, "| currently", time)
      } else {
        print("no prediction")
      }
    }
  }
}
