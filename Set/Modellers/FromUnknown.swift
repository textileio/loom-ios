import Foundation
import Sketches

extension SetSDK {
  func nextFromUnknown(leftId: String, time: Date) -> FromUnknownPrediction? {
    if let place = placesSketch.find(byId: leftId) {
      /* This should also be filtered by some max distance */
      let neighborhood = placesSketch.getKNN(10, toPoint: place.median, limitBy: 100000).filter{$0.id != leftId && $0.count > 10 }
      // count all observed transitions
      var allTransitionsCount = 0
      // collect each distinct inbound probability
      var transitionProbabilities = [Double]()
      // track the id they are associated with
      var transitionIds = [String]()
      // scan through each neighbor
      for neighbor in neighborhood {
        // find all inbound trips to that neighbor
        for transition in transitionsSketch.queryFrom(leftId: neighbor.id) {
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
      //      let X = checkInSketch.valueOf(time) + (20*60) // add 20 minutes
      /* TODO: we should measure how long it would really take to go from current to target and add it to X */
      let searchThreshold = 60 * 60.0 // 1 hour
      var targetWithCheckout = [(id: String, rawProb: Double, timeProb: Double, x: Double)]()


      let baseX = checkInSketch.valueOf(time)
      let searchSpace = 3600.0 * 6 // 6 hours
      let interval = 15.0 * 60.0 // 15 minutes
      let totalMass = placesSketch.places.reduce(0) { $0.0 + $0.1.mass }
      for target in targets {
        var X = baseX
        while X < searchSpace + baseX {
          var transProb = target.1 / Double(allTransitionsCount)

          var massRatio = 0.0
          if let place = placesSketch.find(byId: target.0) {
            massRatio = place.mass / totalMass
          }
          var checkinProb = 0.0
          if let checkin = checkInSketch.find(byAssociation: target.0) {
            checkinProb = checkin.cdf(X)
          }
          var checkoutProb = 0.0
          if let checkout = checkOutSketch.find(byAssociation: target.0) {
            checkinProb = 1.0 - checkout.cdf(X)
          }
          var occProb = 0.0
          if let occ = occurrencesSketch.find(byAssociation: target.0) {
            occProb = occ.pdf(X)
          }
          let prob = (transProb + massRatio + checkinProb + checkoutProb + occProb) / 5.0
          targetWithCheckout.append((id: target.0, rawProb: transProb, timeProb: prob, x: X))
          X += interval
        }
      }
      if let maxTarget = targetWithCheckout.max(by: { $0.timeProb < $1.timeProb }) {
        return FromUnknownPrediction(leftId: leftId,
                                     rightId: maxTarget.id,
                                     arrival: SetTimePrediction(checkInSketch.valueTo(maxTarget.x, date: time), confidence: maxTarget.timeProb),
                                     probability: maxTarget.rawProb * maxTarget.timeProb)
      }
    }
    
    return nil
  }
  
}
