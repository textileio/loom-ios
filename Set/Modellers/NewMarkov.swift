import Foundation
import Sketches

extension SetSDK {
//  func nextFromMarkovOld(leftId: String, duration: TimeInterval, time: Date) -> MarkovPrediction? {
//    let time = roundTimeUpToFive(time)
//    // count up all the transitions out of this Place
//    var allTransitionsCount = 0
//    // grab up all the data 
//    var targets = [(id: String, transCount: Int, durProb: Double, between: TimeInterval)]()
//    targets = transitionsSketch.queryFrom(leftId: leftId).map {
//      var durProb = 0.0
//      if let dur = durationsSketch.find(byAssociation: $0.id) {
//        durProb = dur.cdf(duration)
//      }
//      return (id: $0.rightId, transCount: $0.count, durProb: durProb, between: $0.between)
//    }
//    allTransitionsCount = targets.reduce(0) { $0.0 + $0.1.transCount }
//
//    let searchSpace: TimeInterval = 3600.0 * 24 // 6 hours
//    var top = time
//    top.addTimeInterval(searchSpace)
//    let interval: TimeInterval = 15.0 * 60.0 // 15 minutes
//    let totalMass = placesSketch.places.reduce(0) { $0.0 + $0.1.mass }
//    var X = time
//    while X < top {
//      let stayingProbability = getProbabilityAtTime(byAssociation: leftId, atTime: X)
//      let stayingProbabilityValue = stayingProbability.sum / Double(stayingProbability.count)
//      var maxValue = 0.0
//      var maxChoice: (id: String, rawProb: Double, timeProb: Double, time: Date)?
//      var choiceBetween: TimeInterval = 0.0
//      for target in targets {
//        let transProb = Double(target.transCount) / Double(allTransitionsCount)
//        var massRatio = 0.0
//        if let place = placesSketch.find(byId: target.id) {
//          massRatio = place.mass / totalMass
//        }
//        let temporalProbability = getProbabilityAtTime(byAssociation: target.id, atTime: X)
//        let temporalProbabilityValue = temporalProbability.sum / Double(temporalProbability.count)
//        let prob = (transProb + massRatio + temporalProbability.sum + target.durProb) / Double(temporalProbability.count + 3)
//        if maxValue < prob && 0.5 < prob {
//          maxValue = temporalProbabilityValue
//          maxChoice = (id: target.id, rawProb: prob, timeProb: temporalProbabilityValue, time: X)
//          choiceBetween = target.between
//        }
//      }
//      if let maxChoice = maxChoice, maxValue > stayingProbabilityValue {
//        return MarkovPrediction(leftId: leftId,
//                                rightId: maxChoice.id,
//                                duration: maxChoice.time.timeIntervalSince(time),
//                                transitionDuration: choiceBetween,
//                                probability: maxChoice.rawProb * maxChoice.timeProb,
//                                normalization: 1.0,
//                                peakRightId: maxChoice.id,
//                                peakDuration: maxChoice.time.timeIntervalSince(time),
//                                peakProbability: maxChoice.rawProb * maxChoice.timeProb)
//      }
//      X.addTimeInterval(interval)
//    }
//    return nil
//  }

  func nextFromMarkov(leftId: String, duration: TimeInterval, time: Date) -> Array<MarkovPrediction>? {
    if let results = allNextFromMarkov(leftId: leftId, duration: duration, time: time), results.count > 0 {
      return [results[0]]
    }
    return nil
  }

  func checkinProbability(associationId: String, atTime: Date, totalMass: Double) -> Double {
    var massRatio = 0.0
    if let place = placesSketch.find(byId: associationId) {
      massRatio = place.mass / totalMass
    }
    var checkinProb = 0.0
    var checkoutProb = 0.0
    var occProb = 0.0
    var X = checkInSketch.valueOf(atTime)
    if let checkin = checkInSketch.find(byAssociation: associationId) {
      // add a buffered allowance at both sides
      let mid = checkin.domainMin + ((checkin.domainMax - checkin.domainMin) / 2)
      // scale the X to allow for 20% greater at both ends of checkin/out domains
      let scaledX = mid + (X - mid) * 0.9
      // scale X to allow 30% less for checkout... we need to get there before we normally leave!
      checkinProb = checkin.cdf(scaledX)
      if let occ = occurrencesSketch.find(byAssociation: associationId) {
        let windows = max(1.0, ceil((occ.domainMax - occ.domainMin) / (60.0)))
        let mid = occ.domainMin + ((occ.domainMax - occ.domainMin) / 2)
        occProb = occ.pdf(X) / (1.0 / windows)
      }
    }
    return massRatio * checkinProb * occProb
  }

//  func checkoutProbability(associationId: String, atTime: Date, totalMass: Double) -> Double {
//    var massRatio = 0.0
//    if let place = placesSketch.find(byId: associationId) {
//      massRatio = place.mass / totalMass
//    }
//    var checkoutProb = 0.0
//    var occProb = 0.0
//    var X = checkOutSketch.valueOf(atTime)
//    if let checkout = checkOutSketch.find(byAssociation: associationId) {
//      // add a buffered allowance at both sides
//      let mid = checkout.domainMin + ((checkout.domainMax - checkout.domainMin) / 2)
//      // scale the X to allow for 20% greater at both ends of checkin/out domains
//      let scaledX = mid + (X - mid) * 0.9
//      // scale X to allow 30% less for checkout... we need to get there before we normally leave!
//      checkoutProb = 1.0 - checkout.cdf(X)
//      if let occ = occurrencesSketch.find(byAssociation: associationId) {
//        let windows = max(1.0, ceil((occ.domainMax - occ.domainMin) / (60.0)))
//        let mid = occ.domainMin + ((occ.domainMax - occ.domainMin) / 2)
//        occProb = occ.pdf(X) / (1.0 / windows)
//      }
//    }
//    return massRatio * checkoutProb * occProb
//  }

  func allNextFromMarkov(leftId: String, duration: TimeInterval, time: Date) -> Array<MarkovPrediction>? {
    let time = roundTimeUpToWhole(time)
    // grab up all the data
    var targets = transitionsSketch.queryFrom(leftId: leftId)
    // count up all the transitions out of this Place
    let allTransitionsCount = targets.reduce(0) { $0.0 + $0.1.count }

    // exit to signal that this is an unknown state
    if allTransitionsCount < 2 { return nil }
    // else, let's find some results...
    var results = [(id: String, rawProb: Double, timeProb: Double, finalTime: Date, between: TimeInterval)]()

    let searchSpace: TimeInterval = 3600.0 * 12 // 24 hours
    var top = time.addingTimeInterval(searchSpace)
    let interval: TimeInterval = 15.0 * 60.0 // 15 minutes
    let totalMass = placesSketch.places.reduce(0) { $0.0 + $0.1.mass }
    var X = time.addingTimeInterval(interval)
    var totalProb = 0.0

    while X < top {
//      let stayingProbability = getProbabilityAtTime(byAssociation: leftId, atTime: X)
//      let stayingProbabilityValue = stayingProbability.sum / Double(stayingProbability.count)
      for target in targets {
        var durProb = 0.0
        if let dur = durationsSketch.find(byAssociation: target.id) {
          durProb = dur.cdf(duration + X.timeIntervalSince(time))
        }
        let transProb = Double(target.count) / Double(allTransitionsCount)
        let checkinProb = checkinProbability(associationId: target.rightId, atTime: X, totalMass: totalMass)

        let prob = transProb * durProb * checkinProb
        let newResult = (id: target.rightId,
                         rawProb: prob,
                         timeProb: checkinProb,
                         finalTime: X,
                         between: target.between)

        if let idx = results.index(where: { $0.id == newResult.id }) {
          // only keep if it is an improvement of 5% by going longer
          if 1.05 * results[idx].rawProb < newResult.rawProb {
            results[idx] = newResult
          }
        } else {
          results.append(newResult)
        }
      }
      X = X.addingTimeInterval(interval)
    }
    results = results
      .sorted(by: { $0.0.rawProb > $0.1.rawProb })
    results.prefix(5)
    totalProb += results.reduce(0) { $0.0 + $0.1.rawProb }
    if results.count > 0 { print("best", results[0].rawProb, results[0].finalTime.description(with: Locale.current) ) } else { print("empty") }
    let finalResults = results.map {
      return MarkovPrediction(leftId: leftId,
                       rightId: $0.id,
                       duration: $0.finalTime.timeIntervalSince(time),
                       transitionDuration: $0.between,
                       probability: $0.rawProb / totalProb,
                       normalization: 1.0,
                       leftEnd: $0.finalTime
      )
    }
    return finalResults
  }
}
