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
      for t in tops {
        print("top", t)
      }
      var targets: [(String, Double)] = []
      // group by ID and sum probability (to be divided later by allTransitionsCount
      Set(tops.map { $0.0 }).forEach { trans in targets += [(trans, tops.filter { $0.0 == trans }.reduce(0) { $0 + Double($1.1) })] }
      for t in targets {
        print("targ",t)
      }
      /* Below is how we should further refine the prediction based on exactly the time now */
      // track the optimal next checkin at the Target and its probability
      let checkinProb = [(checkin: Double, probability: Double)]()
      let X = checkins.valueOf(time)
      let searchThreshold = 60 * 60.0 // 1 hour
      var targetWithCheckout = [(id: String, rawProb: Double, timeProb: Double, x: Double)]()
      for target in targets {
        // get the CheckIn histogram for our target
        nestedIf: if let histogram = checkins.find(byAssociation: target.0) {
          // ignore places we have never seen around this time
          print("range",histogram.domainMax, histogram.domainMin, X)
          print(checkins.histograms.count)
          if histogram.domainMax < X - searchThreshold {
            print("breakmaX", X - searchThreshold, histogram.domainMax)
            break nestedIf
          } else if histogram.domainMin > X + searchThreshold {
            print("breakmiN", X + searchThreshold, histogram.domainMin)
            break nestedIf
          }
          if histogram.domainMax < X {
            targetWithCheckout.append((id: target.0, rawProb: target.1, timeProb: 1.0, x: histogram.domainMax))
          } else if histogram.domainMin > X { // means the domain is small, so just grab the midpoint
            let m = histogram.median ?? (histogram.domainMax - histogram.domainMin) / 2 + histogram.domainMin
            let timeProb = histogram.cdf(m)
            targetWithCheckout.append((id: target.0, rawProb: target.1, timeProb: timeProb, x: m))
          } else {
            let timeProb = histogram.cdf(X)
            targetWithCheckout.append((id: target.0, rawProb: target.1, timeProb: timeProb, x: X))
          }
          
        }
      }
      for t in targetWithCheckout {
        print("cout",t)
      }
      let finalObservedTransitions = targetWithCheckout.reduce(0) { $0 + $1.1 }
      let maxInbound = targetWithCheckout.max { $0.rawProb * $0.timeProb / finalObservedTransitions < $1.rawProb * $1.timeProb / finalObservedTransitions }
      /* TODO: We should actually look for Ties within the set
         and then smartly choose a winner. An easy first guess is 
         pick the winner that is closest to the current now (X)
      */
      /* TODO: convert the X value tuple.x, back to a Date value */
      print("Prediction", maxInbound)
    }
  }
}
