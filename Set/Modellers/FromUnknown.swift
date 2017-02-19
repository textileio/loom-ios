import Foundation
import Sketches

extension SetSDK {

  func roundTimeUpToWhole(_ time: Date) -> Date {
    // This section just makes the api always give back whole 5 minute dates
    // I needed to do this, or the minor variations between a prediction now and another one 10 seconds from now, may make the predicted exit data move around a bit
    // find nearest whole minute
    let calendar = Calendar.current
    let round2sixty = 60 - calendar.component(.second, from: time) % 60
    let finalDate = calendar.date(byAdding: .second, value: round2sixty, to: time)!
    let round2fifteen = 15 - calendar.component(.minute, from: finalDate) % 15
    return calendar.date(byAdding: .minute, value: round2fifteen, to: finalDate)!
  }

  func nextFromUnknown(leftId: String, time: Date) -> FromUnknownPrediction? {
    if let place = placesSketch.find(byId: leftId) {
      let time = roundTimeUpToWhole(time)
      /* This should also be filtered by some max distance */
      let neighborhood = placesSketch.getKNN(10, toPoint: place.median, limitBy: 100000).filter{$0.id != leftId && $0.count > 10 }
      // count all observed transitions
      var allTransitionsCount = 0
      // collect each distinct inbound probability
      var transitionProbabilities = [Double]()
      // collect each distinct inbound probability
      var transitionBetweens = [Double]()
      // track the id they are associated with
      var transitionIds = [String]()
      var targets = [(String, Double, Double)]()
      // scan through each neighbor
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
      
      let searchSpace: TimeInterval = 3600.0 * 18 // 18 hours
      var top = time.addingTimeInterval(searchSpace)
      let interval: TimeInterval = 15.0 * 60.0 // 15 minutes
      let totalMass = placesSketch.places.reduce(0) { $0.0 + $0.1.mass }
      var X = time.addingTimeInterval(interval)
      var totalProb = 0.0
      var results = [(id: String, rawProb: Double, timeProb: Double, finalTime: Date, between: TimeInterval)]()

      while X < top {
        let stayProbability = stayingProbability(byAssociation: leftId, atTime: X)
        for target in targets {
          let transProb = target.1 / Double(allTransitionsCount)
          let checkinProb = checkinProbability(byAssociation: target.0, atTime: X, totalMass: totalMass)

          let prob = transProb * checkinProb * (1.0 - stayProbability)
          if checkinProb > 0.0 {
            print("uk:", transProb, checkinProb, (1.0 - stayProbability))
          }

          let newResult = (id: target.0,
                           rawProb: prob,
                           timeProb: checkinProb,
                           finalTime: X,
                           between: target.2)

          if let idx = results.index(where: { $0.id == newResult.id }) {
            // only keep if it is an improvement of 10% by going longer
            if 1.1 * results[idx].rawProb < newResult.rawProb {
              results[idx] = newResult
            }
          } else {
            results.append(newResult)
          }
        }
        X = X.addingTimeInterval(interval)
      }
      results = results
        .filter{ $0.rawProb > 0.0 }
        .sorted(by: { $0.0.rawProb > $0.1.rawProb })
      totalProb += results.reduce(0) { $0.0 + $0.1.rawProb }

      if let maxTarget = results.max(by: { $0.rawProb < $1.rawProb }), maxTarget.rawProb > 0 {
        return FromUnknownPrediction(leftId: leftId,
                                     rightId: maxTarget.id,
                                     arrival: SetTimePrediction(
                                                maxTarget.finalTime.addingTimeInterval(maxTarget.between),
                                                confidence: maxTarget.timeProb / totalProb),
                                     probability: maxTarget.rawProb / totalProb)
      }
    }
    
    return nil
  }
  
}
