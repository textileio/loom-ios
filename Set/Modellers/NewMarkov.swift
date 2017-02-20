import Foundation
import Sketches

extension SetSDK {
  func nextFromMarkov(leftId: String, duration: TimeInterval, time: Date) -> Array<MarkovPrediction>? {
    if let results = allNextFromMarkov(leftId: leftId, duration: duration, time: time), results.count > 0 {
      return [results[0]]
    }
    return nil
  }

  /* Predict the temporal probability of Checking In to a place atTime  */
  func checkinProbability(byAssociation: String, atTime: Date, useWeekday: Bool = false) -> Double {
    var checkinProb = 0.0
    var occProb = 0.0
    var X = checkInSketch.valueOf(atTime)
    if let checkin = checkInSketch.find(byAssociation: byAssociation) {
      if X > checkin.domainMax {
        checkinProb = 0.8 * log(checkin.domainMax + 1.0) / log(X + 1.0)
      } else if X < checkin.domainMin {
        // Even though we haven't seen you yet, there is sooome prob you checkin
        checkinProb = 0.8 * log(X + 1.0) / log(checkin.domainMin + 1.0)
      } else {
        checkinProb = (2.0 - checkin.cdf(X)) / 2.0
      }

      // now find the Prob of just being there at all
      if let occ = occurrencesSketch.find(byAssociation: byAssociation) {
        if X > occ.domainMax {
          occProb = 0.2 * log(occ.domainMax + 1.0) / log(X + 1.0)
        } else if X < occ.domainMin {
          // Even though we haven't seen you yet, there is sooome prob you will stay
          occProb = 0.2 * log(X + 1.0) / log(occ.domainMin + 1.0)
        } else {
          occProb = (2.0 - occ.cdf(X)) / 2.0
        }
      }
    }
    if useWeekday {
      var dailyProb = 1.0
      X = weekDaySketch.valueOf(atTime)
      if let daily = weekDaySketch.find(byAssociation: byAssociation) {
        if X > daily.domainMax {
          dailyProb = 0.5 * log(daily.domainMax + 1.0) / log(X + 1.0)
        } else if X < daily.domainMin {
          // Even though we haven't seen you yet, there is sooome prob you will stay
          dailyProb = 0.5 * log(X + 1.0) / log(daily.domainMin + 1.0)
        } else {
          dailyProb = (2.0 - daily.cdf(X)) / 2.0
        }
      }
      return checkinProb * occProb * dailyProb
    }
    return checkinProb * occProb
  }

  /* Calculate the prob that you'll stay at the current place you are seen at atTime */
  func stayingProbability(byAssociation: String, atTime: Date) -> Double {
    var occProb = 0.0
    let X = occurrencesSketch.valueOf(atTime)
    if let occ = occurrencesSketch.find(byAssociation: byAssociation) {
      //occProb = max(min(1.0 - occ.cdf(X), occ.pdf(X)), 0.1)

      if X > occ.domainMax {
        occProb = 0.2 * log(occ.domainMax + 1.0) / log(X + 1.0)
      } else if X < occ.domainMin {
        // Even though we haven't seen you yet, there is sooome prob you will stay
        occProb = 0.2 * log(X + 1.0) / log(occ.domainMin + 1.0)
      } else {
        occProb = (2.0 - occ.cdf(X)) / 2.0
      }

    }
    return occProb
  }

  func allNextFromMarkov(leftId: String, duration: TimeInterval, time: Date) -> Array<MarkovPrediction>? {
    let time = roundTimeUpToWhole(time)
    // grab up all the data
    let targets = transitionsSketch.queryFrom(leftId: leftId)
    // count up all the transitions out of this Place
    let allTransitionsCount = targets.reduce(0) { $0.0 + $0.1.count }

    let useWeekday = false
    // exit to signal that this is an unknown state
    if allTransitionsCount < 2 { return nil }
    // else, let's find some results...
    var results = [(id: String, rawProb: Double, timeProb: Double, finalTime: Date, between: TimeInterval)]()

    let searchSpace: TimeInterval = 3600.0 * 18 // 18 hours
    let top = time.addingTimeInterval(searchSpace)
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
          durProb = dur.cdf(curdur)
        }
        let transProb = Double(target.count) / Double(allTransitionsCount)
        // TODO. move the massratio out of the pure time calc
        var massRatio = 0.0
        if let place = placesSketch.find(byId: target.rightId) {
          massRatio = place.mass / totalMass
        }
        let checkinProb = checkinProbability(byAssociation: target.rightId, atTime: X, useWeekday: useWeekday)

        let prob = ((transProb + durProb + massRatio) / 3.0)
        // ((checkinProb + (1.0 - stayProbability)) / 2)
        let timeProb = checkinProb / (1.0 - stayProbability)

        let newResult = (id: target.rightId,
                         rawProb: prob,
                         timeProb: timeProb,
                         finalTime: X,
                         between: target.between)

        if let idx = results.index(where: { $0.id == newResult.id }) {
          // only keep if it is an improvement of 0.1% by going longer
          let diff = 1.0 + (ceil(newResult.finalTime.timeIntervalSince(results[idx].finalTime) / 60.0) / 800.0)
          if diff * results[idx].timeProb < newResult.timeProb {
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
                       probability: $0.rawProb / totalProb,
                       normalization: 1.0,
                       leftEnd: $0.finalTime
      )
    }
    return finalResults
  }
}
