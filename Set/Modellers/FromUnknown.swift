import Foundation
import Sketches

extension SetSDK {

  func roundTimeUpToFive(_ time: Date) -> Date {
    // This section just makes the api always give back whole 5 minute dates
    // I needed to do this, or the minor variations between a prediction now and another one 10 seconds from now, may make the predicted exit data move around a bit
    // find nearest whole minute
    let calendar = Calendar.current
    let round2sixty = 60 - calendar.component(.second, from: time) % 60
    let finalDate = calendar.date(byAdding: .second, value: round2sixty, to: time)!
    let round2five = 5 - calendar.component(.minute, from: finalDate) % 5
    return calendar.date(byAdding: .minute, value: round2five, to: finalDate)!
  }

  func getProbabilityAtTime(byAssociation association: String, atTime time: Date) -> (sum: Double, count: Int) {
    var checkinProb = 0.0
    var X = checkInSketch.valueOf(time)
    if let checkin = checkInSketch.find(byAssociation: association) {
      checkinProb = checkin.cdf(X)
    }
    var checkoutProb = 0.0
    X = checkOutSketch.valueOf(time)
    if let checkout = checkOutSketch.find(byAssociation: association) {
      checkoutProb = 1.0 - checkout.cdf(X)
    }
    var occProb = 0.0
    X = occurrencesSketch.valueOf(time)
    if let occ = occurrencesSketch.find(byAssociation: association) {
      occProb = occ.pdf(X)
    }
    return (sum: (checkinProb + checkoutProb + occProb), count: 3)
  }

  func nextFromUnknown(leftId: String, time: Date) -> FromUnknownPrediction? {
    if let place = placesSketch.find(byId: leftId) {
      let time = roundTimeUpToFive(time)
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
      
      var targetWithCheckout = [(id: String, rawProb: Double, timeProb: Double, x: Date)]()

      let searchSpace: TimeInterval = 3600.0 * 6 // 6 hours
      var top = time
          top.addTimeInterval(searchSpace)
      let interval: TimeInterval = 15.0 * 60.0 // 15 minutes
      let totalMass = placesSketch.places.reduce(0) { $0.0 + $0.1.mass }
      for target in targets {
        var X = time
        while X < top {
          let transProb = target.1 / Double(allTransitionsCount)
          var massRatio = 0.0
          if let place = placesSketch.find(byId: target.0) {
            massRatio = place.mass / totalMass
          }
          let temporalProbability = getProbabilityAtTime(byAssociation: target.0, atTime: X)
          let prob = (transProb + massRatio + temporalProbability.sum) / Double(temporalProbability.count + 2)
          targetWithCheckout.append((id: target.0, rawProb: transProb, timeProb: prob, x: X))
          X.addTimeInterval(interval)
        }
      }
      if let maxTarget = targetWithCheckout.max(by: { $0.timeProb < $1.timeProb }) {
        return FromUnknownPrediction(leftId: leftId,
                                     rightId: maxTarget.id,
                                     arrival: SetTimePrediction(maxTarget.x, confidence: maxTarget.timeProb),
                                     probability: maxTarget.rawProb * maxTarget.timeProb)
      }
    }
    
    return nil
  }
  
}
