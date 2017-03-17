import Foundation
import Sketches

extension SetSDK {
  
  func nextFromMarkov(leftId: String, duration: TimeInterval? = nil, time: Date, knownEndTime: Bool = false, forcePrediction: Bool = false, minDistanceInMeters: Double? = nil, maxDistanceInMeters: Double? = nil) -> Array<MarkovPrediction>? {
    if let results = allNextFromMarkov(leftId: leftId, duration: duration, time: time, knownEndTime: knownEndTime, forcePrediction: forcePrediction, minDistanceInMeters: minDistanceInMeters, maxDistanceInMeters: maxDistanceInMeters), results.count > 0 {
      return [results[0]]
    }
    return nil
  }

  /* Predict the Prob of checking into a Place atTime  */
  func checkinProbability(byAssociation: String, atTime: Date, useWeekday: Bool = false) -> Double {
    var occProb = 0.0
    var X = occurrencesSketch.valueOf(atTime)
    // First find Prob of just being there *at all*
    if let occ = occurrencesSketch.find(byAssociation: byAssociation) {
      if X < occ.domainMin || X > occ.domainMax {
        return 0.0
      }
      occProb = occ.probWindow(X, withWindow: 60.0 * 15, isCentered: true)
    }
    var cinProb = 0.1

    if let cin = checkInSketch.find(byAssociation: byAssociation) {
      // check that we have ever seen evidence of a checkin near this time.
      // if only 1 checkin ever, it will create a 30min window at least
      let window = max(60.0 * 30, cin.domainMax - cin.domainMin)
      X = checkInSketch.valueOf(atTime)
      if X > cin.domainMax + window {
        return 0.0
      }
      cinProb = max(cin.probWindow(X, withWindow: 60.0 * 45, isCentered: true), 0.1)
      // Adjust cinProb 'up' if we have a high probability of checkin within
      // a ~15 minut window. This is different from our staying probability
      // calculation below, where we adjust 'down' using 1 - coutProb
      // probability...
    }
    occProb *= cinProb

    if useWeekday {
      var weekProb = 0.0
      X = weekDaySketch.valueOf(atTime)
      if let daily = weekDaySketch.find(byAssociation: byAssociation) {
        // Setting withWindow = 0 should just give us plain old PDF
        weekProb = daily.probWindow(X, withWindow: 0, isCentered: true)
        if weekProb == 0.0 {
          return 0.0
        }
      }
      occProb *= weekProb
    }
    return occProb
  }

  /* Calculate Prob that you'll stay at a Place at atTime */
  func stayingProbability(byAssociation: String, atTime: Date, useWeekday: Bool = false) -> Double {
    var occProb = 0.0
    var coutProb = 0.1
    // Adjust for checkout probability within 15 minutes of current time...
    if let cout = checkOutSketch.find(byAssociation: byAssociation) {
      let X = checkOutSketch.valueOf(atTime)
      coutProb = max(cout.probWindow(X, withWindow: 60.0 * 15, isCentered: true), 0.1)
      // Adjust occProb 'down' if we have a high probability of checkout within
      // a ~15 minut window, otherwise 1 - coutProb will 'take care of itself'
      // by usually being (1 - 0.0). i.e., we basically leave occProb alone :)
      // This is different from our checkin probability calculation above, where
      // we adjust 'up' using the cinProb probability...
    }
    occProb = (1 - coutProb)
    
    if useWeekday {
      var weekProb = 0.0
      let X = weekDaySketch.valueOf(atTime)
      if let daily = weekDaySketch.find(byAssociation: byAssociation) {
        // Setting withWindow = 0 should just give us plain old PDF
        weekProb = daily.probWindow(X, withWindow: 1, isCentered: true)
      }
      occProb *= weekProb
    }
    return occProb
  }

  func allNextFromMarkov(leftId: String, duration: TimeInterval? = nil, time: Date, knownEndTime: Bool = false, forcePrediction: Bool = false, minDistanceInMeters: Double? = nil, maxDistanceInMeters: Double? = nil) -> Array<MarkovPrediction>? {
    // This method is (kind of) equivalent to a Viterbi Forward Algorithm!
    // That means there should be some ways to make this more efficient in the future...
    var time = time
    if knownEndTime == false {
      time = roundTimeUpToWhole(time)
    }
    // Grab up all the data
    var targets = transitionsSketch.queryFrom(leftId: leftId)

    // Filter our possible transitions by any Distance limits included
    if maxDistanceInMeters != nil || minDistanceInMeters != nil {
      let maxD = maxDistanceInMeters ?? DBL_MAX
      let minD = minDistanceInMeters ?? DBL_MIN
      if let leftPoint = placesSketch.find(byId: leftId) {
        targets = targets.filter { target in
          if let rightPoint = placesSketch.find(byId: target.rightId) {
            let transitionDistance = haversineDistance(pointA: leftPoint.median, pointB: rightPoint.median)
            if minD < transitionDistance && transitionDistance < maxD {
              return true
            }
          }
          return false 
        }
      }
    }

    // Count up all the transitions out of this Place
    let allTransitionsCount = targets.reduce(0) { $0.0 + $0.1.count }

    // We aren't going to worry about the day of week right now
    var useWeekday = false

    // Exit to signal that this is an unknown state
    if allTransitionsCount < 2 { return nil }
    // check if we have enough information to start using Day of Week
    if allTransitionsCount > 5 {
      useWeekday = true
    }

    // Else, let's find some results...
    var results = [(id: String, rawProb: Double, timeProb: Double,
                    finalTime: Date, between: TimeInterval, stayProb: Double,
                    transProb: Double, sortProb: Double)]()

    // knownEndTime can be used to signal that the user has already left,
    // so we aren't looking for a prediction in the future, we are looking for 
    // the best guess right now. Longest search is 18 hours shortest is 15 mins
    let searchSpace: TimeInterval = knownEndTime ? 60.0 * 15 : 3600.0 * 18

    // Top is the max time that we'll search out to... if we have knownEndTime
    // then we don't need to search out past that
    let top = knownEndTime ? time : time.addingTimeInterval(searchSpace)

    let interval: TimeInterval = 15.0 * 60.0  // 15 minutes
    var X = time

    while X <= top {
      // Compute staying Prob, which is 0 if we have a knownEndTime
      let stayProb = (knownEndTime ? 0.0 : stayingProbability(byAssociation: leftId, atTime: X))
      for target in targets {
        // Compute semi-Markov Probs
        let transProb = Double(target.count) / Double(allTransitionsCount)
        //let semiProb = transProb * durProb  // Overall semi-Markov Prob

        let checkinTime = X.addingTimeInterval(target.between)
        let checkinProb = checkinProbability(byAssociation: target.rightId, atTime: checkinTime, useWeekday: useWeekday)
        
        if checkinProb < 0.001 && forcePrediction == false {
          continue
        }
        
        var rawProb = transProb // * durProb //transProb * checkinProb * max((1 - stayProb), durProb)

        // if accounting for Duration, add it to the equation
        if let givenDuration = duration {
          var durProb = 0.0
          if let dur = durationsSketch.find(byAssociation: target.id) {
            let curDur = givenDuration + X.timeIntervalSince(time)
            // We use CDF here because we want prob of being there for *any*
            // amount of time from 0 to curDur minutes
            durProb = dur.probWindow(curDur, withWindow: 60.0 * 15, isCentered: true)
          }
          rawProb *= durProb
        }

        let sortProb = rawProb  // For now we treat these as the same...
        let newResult = (id: target.rightId,
                         rawProb: rawProb,
                         timeProb: checkinProb,
                         finalTime: X,
                         between: target.between,
                         stayProb: stayProb,
                         transProb: transProb,
                         sortProb: sortProb)

        if let idx = results.index(where: { $0.id == newResult.id }) {
          if results[idx].sortProb < newResult.sortProb {
            results[idx] = newResult
          }
        } else {
          results.append(newResult)
        }
      }
      X = X.addingTimeInterval(interval)
    }

    results = results
      .filter{ $0.sortProb > 0.0 }
      .sorted(by: { $0.0.sortProb > $0.1.sortProb })
    // Scaling value for all Probs
    let totalProb = results.reduce(0) { $0.0 + $0.1.sortProb }
    // A mechanism to stop over-reporting Probs at the start of the app
    let informationRatio = min(Double(allTransitionsCount) / 40.0, 1.0)

    let finalDur = duration ?? 0.0
    let finalResults = results.map { maxTarget in
//      MarkovPrediction(leftId: leftId,
//                       rightId: $0.id,
//                       duration: $0.finalTime.timeIntervalSince(time) + finalDur,
//                       transitionDuration: $0.between,
//                       probability: informationRatio *( $0.rawProb/totalProb),
//                       normalization: 1.0,
//                       leftEnd: $0.finalTime
//
//      )

      MarkovPrediction(leftId: leftId,
                        rightId: maxTarget.id,
                        arrival: SetTimePrediction(
                          maxTarget.finalTime.addingTimeInterval(maxTarget.between),
                          confidence: informationRatio * maxTarget.timeProb),
                        probability: informationRatio * maxTarget.rawProb / totalProb,
                        leftEnd: maxTarget.finalTime)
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

