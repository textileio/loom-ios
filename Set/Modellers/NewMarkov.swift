import Foundation
import Sketches

extension SetSDK {
  func nextFromMarkov(leftId: String, duration: TimeInterval, time: Date) -> Array<MarkovPrediction>? {
    if let results = allNextFromMarkov(leftId: leftId, duration: duration, time: time), results.count > 0 {
      return [results[0]]
    }
    return nil
  }

  func checkinProbability(byAssociation: String, atTime: Date, totalMass: Double) -> Double {
    var massRatio = 0.0
    if let place = placesSketch.find(byId: byAssociation) {
      massRatio = place.mass / totalMass
    }
    var checkinProb = 0.0
    var occProb = 0.0
    var X = checkInSketch.valueOf(atTime)
    if let checkin = checkInSketch.find(byAssociation: byAssociation) {
      // add a buffered allowance at both sides
      let mid = checkin.domainMin + ((checkin.domainMax - checkin.domainMin) / 2)
      // scale the X to allow for 20% greater at both ends of checkin/out domains
      let scaledX = mid + (X - mid) * 0.9
      // scale X to allow 30% less for checkout... we need to get there before we normally leave!
      checkinProb = checkin.cdf(scaledX)
      if let occ = occurrencesSketch.find(byAssociation: byAssociation) {
        occProb = max(min(1.0 - occ.cdf(X), occ.pdf(X)), 0.1)
      }
    }
    var dailyProb = 1.0
    X = weekDaySketch.valueOf(atTime)
    if let daily = weekDaySketch.find(byAssociation: byAssociation) {
      dailyProb = (daily.pdf(X) + 1.0) / 2.0
    }
    return massRatio * ((checkinProb + occProb + dailyProb) / 3)
  }

  func stayingProbability(byAssociation: String, atTime: Date) -> Double {
    var occProb = 0.0
    let X = occurrencesSketch.valueOf(atTime)
    if let occ = occurrencesSketch.find(byAssociation: byAssociation) {
      occProb = max(min(1.0 - occ.cdf(X), occ.pdf(X)), 0.1)
    }
    return occProb
  }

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

    let searchSpace: TimeInterval = 3600.0 * 18 // 18 hours
    var top = time.addingTimeInterval(searchSpace)
    let interval: TimeInterval = 15.0 * 60.0 // 15 minutes
    let totalMass = placesSketch.places.reduce(0) { $0.0 + $0.1.mass }
    var X = time
    var totalProb = 0.0
    while X < top {
      let stayProbability = stayingProbability(byAssociation: leftId, atTime: X)
      for target in targets {
        var durProb = 0.0
        if let dur = durationsSketch.find(byAssociation: target.id) {
          let curdur = duration + X.timeIntervalSince(time)
          if curdur > dur.domainMax {
            durProb = dur.domainMax / curdur
          } else {
            durProb = dur.cdf(curdur)
          }
        }
        let transProb = Double(target.count) / Double(allTransitionsCount)
        let checkinProb = checkinProbability(byAssociation: target.rightId, atTime: X, totalMass: totalMass)

        let prob = transProb * durProb * checkinProb * (1.0 - stayProbability)
        let timeProb = checkinProb / (1.0 - stayProbability)

        let newResult = (id: target.rightId,
                         rawProb: prob,
                         timeProb: timeProb,
                         finalTime: X,
                         between: target.between)

        if let idx = results.index(where: { $0.id == newResult.id }) {
          // only keep if it is an improvement of 1% by going longer
          if 1.01 * results[idx].rawProb < newResult.rawProb {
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
    let finalResults = results.map {
      MarkovPrediction(leftId: leftId,
                       rightId: $0.id,
                       duration: $0.finalTime.timeIntervalSince(time),
                       transitionDuration: $0.between,
                       probability: $0.rawProb,
                       normalization: 1.0,
                       leftEnd: $0.finalTime
      )
    }
    return finalResults
  }
}
