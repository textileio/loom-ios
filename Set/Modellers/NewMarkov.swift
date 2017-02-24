import Foundation
import Sketches

extension SetSDK {
  func nextFromMarkov(leftId: String, duration: TimeInterval, time: Date, knownEndTime: Bool = false) -> Array<MarkovPrediction>? {
    if let results = allNextFromMarkov(leftId: leftId, duration: duration, time: time, knownEndTime: knownEndTime), results.count > 0 {
      return [results[0]]
    }
    return nil
  }

  /* Predict the temporal probability of Checking In to a place atTime  */
  func checkinProbability(byAssociation: String, atTime: Date, useWeekday: Bool = false) -> Double {
    var occProb = 0.0
    var X = occurrencesSketch.valueOf(atTime)
    // simple hack to keep any checkins before 4am from happening
    if X < 3600 * 2.0 { return occProb }
    // now find the Prob of just being there at all
    if let occ = occurrencesSketch.find(byAssociation: byAssociation) {
      let occPdf = occ.probWindow(X, withWindow: 60.0 * 15, isCentered: true)
      let occCdf = occ.cdf(X)
      if occCdf < 0.9 && X > occ.domainMin {
        occProb = occPdf
      } else {
        return 0.0
      }
    }

    // be sure we don't have super high checkin probability waiting
    if occProb > 0.0 {
      if let cin = checkInSketch.find(byAssociation: byAssociation) {
        X = checkInSketch.valueOf(atTime)
        let cinPdf = cin.probWindow(X, withWindow: 60.0 * 15, isCentered: true)
        if cinPdf > 0.0 {
          occProb = occProb * (1.0 + (0.5 * cinPdf))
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
      return occProb * dailyProb
    }
    return occProb
  }

  /* Calculate the prob that you'll stay at the current place you are seen at atTime */
  func stayingProbability(byAssociation: String, atTime: Date, useWeekday: Bool = false) -> Double {
    var occProb = 0.0
    var X = occurrencesSketch.valueOf(atTime)
    // now find the Prob of just being there at all
    if let occ = occurrencesSketch.find(byAssociation: byAssociation) {
      let occPdf = occ.probWindow(X, withWindow: 60.0 * 15, isCentered: true)
      let occCdf = occ.cdf(X)
      if occCdf < 0.98 && X > occ.domainMin {
        occProb = occPdf
      } else {
        return 0.0
      }
    }
    // be sure we don't have super high checkout probability waiting
    if let cout = checkOutSketch.find(byAssociation: byAssociation) {
      X = checkOutSketch.valueOf(atTime)
      let coutPdf = cout.probWindow(X, withWindow: 60.0 * 15, isCentered: true)
      if coutPdf > 0.0 {
        occProb = occProb * (1.0 - (0.5 * coutPdf))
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
      return occProb * dailyProb
    }
    return occProb
  }

  func allNextFromMarkov(leftId: String, duration: TimeInterval, time: Date, knownEndTime: Bool = false) -> Array<MarkovPrediction>? {
    var time = time
    if knownEndTime == false {
      time = roundTimeUpToWhole(time)
    }
    // grab up all the data
    let targets = transitionsSketch.queryFrom(leftId: leftId)
    // count up all the transitions out of this Place
    let allTransitionsCount = targets.reduce(0) { $0.0 + $0.1.count }

    let useWeekday = false
    // exit to signals that this is an unknown state
    if allTransitionsCount < 2 { return nil }
    if let maxT = targets.max(by: { $0.0.count < $0.1.count }) {
      if maxT.count < 3 { return nil }
    }
    // else, let's find some results...
    var results = [(id: String, rawProb: Double, timeProb: Double, finalTime: Date, between: TimeInterval, stay: Double, trans: Double, sortProb: Double, diff: Double)]()
    // knownEndTime can be used to signal that the user has already left,
    // so we aren't looking for a prediction in the future, we are looking for 
    // the best guess right now!
    var searchSpace: TimeInterval = 3600.0 * 18 // 18 hours
    if knownEndTime {
      searchSpace = 60.0 * 15 // 15 minutes
    }
    let top = time.addingTimeInterval(searchSpace)
    let interval: TimeInterval = 15.0 * 60.0 // 15 minutes
    let totalMass = placesSketch.places.reduce(0) { $0.0 + $0.1.mass }
    var X = time
    var totalProb = 0.0
    while X < top {
      var stayProbability = stayingProbability(byAssociation: leftId, atTime: X)
      if knownEndTime {
        stayProbability = 0.0
      }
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

        // hack to ensure that when at home, you never leave in the a.m.
        if massRatio > 0.25 && knownEndTime == false {
          let calendar = Calendar.current
          let hour = calendar.component(.hour, from: X)
          if hour < 4 {
            stayProbability = 1.0
          }
        }

        let checkinTime = X.addingTimeInterval(target.between)
        var checkinProb = checkinProbability(byAssociation: target.rightId, atTime: checkinTime, useWeekday: useWeekday)
        var prob = 0.0
        if massRatio >= 0.05 {
          prob = (transProb * 0.9) + (0.1 * durProb)
        }

        if checkinProb > 1.1 * stayProbability && prob > 0.0 {

          checkinProb -= stayProbability

          // we create a time penalty, since we don't want encourage long times
          var timePenalty = 1.0 - (X.timeIntervalSince(time) / (3600.0 * 48))
          // we have a hard cap of 18 hours, and then the penalty is 100%
          if X.timeIntervalSince(time) / 3600.0 > 18 { timePenalty = 0.0 }
          // sort prob allows a target to differ over time. raw prob will be the same always, so we add its timeProb which will go up and down. we then penalize for very long times
          let sortProb = (prob + checkinProb) * timePenalty

          let newResult = (id: target.rightId,
                           rawProb: prob + checkinProb,
                           timeProb: checkinProb,
                           finalTime: X,
                           between: target.between,
                           stay: stayProbability,
                           trans: transProb,
                           sortProb: sortProb,
                           diff: timePenalty * (prob + checkinProb))

          if let idx = results.index(where: { $0.id == newResult.id }) {
            if results[idx].sortProb < newResult.sortProb {
              results[idx] = newResult
            }
          } else {
            results.append(newResult)
          }
        }
      }
      X = X.addingTimeInterval(interval)
    }

    results = results
      .filter{ $0.sortProb > 0.0 }
      .sorted(by: { $0.0.sortProb > $0.1.sortProb })
    totalProb += results.reduce(0) { $0.0 + $0.1.sortProb }
    /*
    print("")
    var label = "* |"
    print("c | left | label | rawP | timeP | totalP | stayP | diff | finalDur")
    results.forEach {
      let range = $0.id.startIndex..<$0.id.index($0.id.startIndex, offsetBy: 5)
      let subtring = $0.id[range]

      let range2 = leftId.startIndex..<leftId.index(leftId.startIndex, offsetBy: 5)
      let subtring2 = leftId[range2]

      print(label, subtring2, subtring, $0.rawProb, $0.timeProb, totalProb, $0.stay, $0.diff, $0.finalTime.easyPrint())
      label = "  |"
    }
    */

    // A mechanism to stop over-reporting probabilities at the start of the app
    let informationRatio = min(Double(allTransitionsCount) / 40.0, 1.0)

    let finalResults = results.map {
      MarkovPrediction(leftId: leftId,
                       rightId: $0.id,
                       duration: $0.finalTime.timeIntervalSince(time) - duration,
                       transitionDuration: $0.between,
                       probability: informationRatio * $0.rawProb / totalProb,
                       normalization: 1.0,
                       leftEnd: $0.finalTime
      )
    }
    return finalResults
  }
}


extension Date {
  func easyPrint() -> String {
    let dtf = DateFormatter()
    dtf.timeZone = TimeZone.current
    dtf.dateFormat = "dd HH:mm"
    return dtf.string(from: self)
  }
}

