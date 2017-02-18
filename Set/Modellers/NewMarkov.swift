import Foundation
import Sketches

extension SetSDK {
  func nextFromMarkov(leftId: String, duration: TimeInterval, time: Date) -> MarkovPrediction? {
    let time = roundTimeUpToFive(time)
    // count up all the transitions out of this Place
    var allTransitionsCount = 0
    // grab up all the data 
    var targets = [(id: String, transCount: Int, durProb: Double, between: TimeInterval)]()
    targets = transitionsSketch.queryFrom(leftId: leftId).map {
      var durProb = 0.0
      if let dur = durationsSketch.find(byAssociation: $0.id) {
        durProb = dur.cdf(duration)
      }
      return (id: $0.id, transCount: $0.count, durProb: durProb, between: $0.between)
    }
    allTransitionsCount = targets.reduce(0) { $0.0 + $0.1.transCount }

    let searchSpace: TimeInterval = 3600.0 * 12 // 6 hours
    var top = time
    top.addTimeInterval(searchSpace)
    let interval: TimeInterval = 15.0 * 60.0 // 15 minutes
    let totalMass = placesSketch.places.reduce(0) { $0.0 + $0.1.mass }
    var X = time
    while X < top {
      let stayingProbability = getProbabilityAtTime(byAssociation: leftId, atTime: X)
      let stayingProbabilityValue = stayingProbability.sum / Double(stayingProbability.count)
      var maxValue = 0.0
      var maxChoice: (id: String, rawProb: Double, timeProb: Double, time: Date)?
      var choiceBetween: TimeInterval = 0.0
      for target in targets {
        let transProb = Double(target.transCount) / Double(allTransitionsCount)
        var massRatio = 0.0
        if let place = placesSketch.find(byId: target.id) {
          massRatio = place.mass / totalMass
        }
        let temporalProbability = getProbabilityAtTime(byAssociation: target.id, atTime: X)
        let temporalProbabilityValue = temporalProbability.sum / Double(temporalProbability.count)
        if maxValue < temporalProbabilityValue {
          maxValue = temporalProbabilityValue
          let prob = (transProb + massRatio + temporalProbability.sum + target.durProb) / Double(temporalProbability.count + 3)
          maxChoice = (id: target.id, rawProb: prob, timeProb: temporalProbabilityValue, time: X)
          choiceBetween = target.between
        }
      }
      if let maxChoice = maxChoice, maxValue > stayingProbabilityValue {
        return MarkovPrediction(leftId: leftId,
                                rightId: maxChoice.id,
                                duration: maxChoice.time.timeIntervalSince(time),
                                transitionDuration: choiceBetween,
                                probability: maxChoice.rawProb * maxChoice.timeProb,
                                normalization: 1.0,
                                peakRightId: maxChoice.id,
                                peakDuration: maxChoice.time.timeIntervalSince(time),
                                peakProbability: maxChoice.rawProb * maxChoice.timeProb)
      }
      X.addTimeInterval(interval)
    }
    return nil
  }
}
