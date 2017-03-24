import Foundation
import CoreLocation

extension SetSDK {
  /* Begin New 
  */

  func roundTimeUpToWhole(_ time: Date, minutes: Int = 15) -> Date {
    // This section just makes the api always give back whole 5 minute dates
    // I needed to do this, or the minor variations between a prediction now and another one 10 seconds from now, may make the predicted exit data move around a bit
    // find nearest whole minute
    let calendar = Calendar.current
    let round2sixty = 60 - calendar.component(.second, from: time) % 60
    let finalDate = calendar.date(byAdding: .second, value: round2sixty, to: time)!
    let round2fifteen = minutes - calendar.component(.minute, from: finalDate) % minutes
    return calendar.date(byAdding: .minute, value: round2fifteen, to: finalDate)!
  }


  func allNextFromMarkovPoint(location: CLLocationCoordinate2D, duration: TimeInterval? = nil, time: Date, knownEndTime: Bool = false, forcePrediction: Bool = false, minDistanceInMeters: Double? = nil, maxDistanceInMeters: Double? = nil) -> Array<MarkovPrediction> {

    // First, see if the point should actually be considered a known Place
    var leftId = "location"
    if let parent = placesSketch.getPlaceForPoint(toPoint: [location.longitude, location.latitude], toleranceInMeters: 100) {
      leftId = parent.id
      // If we know the place, lets see if we have information about dwell duration
      var duration = duration
      let window: TimeInterval = 10.0 * 60
      if let known = checkOutIn.lastKnownState.value, known.start < time && time < known.end + window {
        duration = time.timeIntervalSince(known.start)
      } else if let uncertain = checkOutIn.uncertainState.value, uncertain.start < time && time < uncertain.end + window {
        duration = time.timeIntervalSince(uncertain.start)
      }
      // run the prediction from the known location
      return allNextFromMarkov(leftId: leftId, duration: duration, time: time, knownEndTime: knownEndTime, forcePrediction: forcePrediction, minDistanceInMeters: minDistanceInMeters, maxDistanceInMeters: maxDistanceInMeters)
    }

    // if no known location was found, run the prediction from the neighborhood of the pure coordinates
    let searchTargets = getTargetsFromPoint(leftId: leftId, location: location, minDistanceInMeters: minDistanceInMeters, maxDistanceInMeters: maxDistanceInMeters)

    let rankedResults = probabilityForTargets(leftId: leftId, targets: searchTargets, duration: duration, time: time, knownEndTime: knownEndTime, forcePrediction: forcePrediction, minDistanceInMeters: minDistanceInMeters, maxDistanceInMeters: maxDistanceInMeters)

    return bestByUniqueTarget(matrix: rankedResults)
  }

  func nextFromMarkov(leftId: String, duration: TimeInterval? = nil, time: Date, knownEndTime: Bool = false, forcePrediction: Bool = false, minDistanceInMeters: Double? = nil, maxDistanceInMeters: Double? = nil) -> Array<MarkovPrediction> {
    
    let results = allNextFromMarkov(leftId: leftId, duration: duration, time: time, knownEndTime: knownEndTime, forcePrediction: forcePrediction, minDistanceInMeters: minDistanceInMeters, maxDistanceInMeters: maxDistanceInMeters)
    if results.count > 0 {
      return [results[0]]
    }
    return results
  }
  
  func allNextFromMarkov(leftId: String, duration: TimeInterval? = nil, time: Date, knownEndTime: Bool = false, forcePrediction: Bool = false, minDistanceInMeters: Double? = nil, maxDistanceInMeters: Double? = nil) -> Array<MarkovPrediction> {

    let connectionThreshold = 3
    var searchTargets = getTargets(leftId: leftId, minDistanceInMeters: minDistanceInMeters, maxDistanceInMeters: maxDistanceInMeters)
    if searchTargets.reduce(0, { $0.0 + $0.1.count }) < connectionThreshold {
      searchTargets = getTargetsFromUnknown(leftId: leftId, minDistanceInMeters: minDistanceInMeters, maxDistanceInMeters: maxDistanceInMeters)
    }

    let rankedResults = probabilityForTargets(leftId: leftId, targets: searchTargets, duration: duration, time: time, knownEndTime: knownEndTime, forcePrediction: forcePrediction, minDistanceInMeters: minDistanceInMeters, maxDistanceInMeters: maxDistanceInMeters)

    return bestByUniqueTarget(matrix: rankedResults)
  }

  func bestByUniqueTarget( matrix rankedResults: [(leftId: String, rightId: String, knownTransitions: Int, departureTime: Date, arrivalTime: Date, stayingP: Double, checkinP: Double, durationP: Double, dayP: Double, computedP: Double?)]) -> Array<MarkovPrediction> {

    var rankedResults = rankedResults
    var uniqueTargets = Set(rankedResults.map { $0.rightId })
    var finalResults = [MarkovPrediction]()
    while uniqueTargets.count > 0 {
      // find the highest ranked result for a target we haven't recorded yet
      var row = rankedResults.removeFirst()
      while !uniqueTargets.contains(row.rightId) {
        row = rankedResults.removeFirst()
      }
      // remove it from available targets
      uniqueTargets.remove(at: uniqueTargets.index(of: row.rightId)!)
      let pRL = row.computedP ?? 0.0
      finalResults.append(
        MarkovPrediction(leftId: row.leftId,
                         rightId: row.rightId,
                         arrival: SetTimePrediction(
                          row.arrivalTime,
                          confidence: row.checkinP),
                         probability: pRL,
                         leftEnd: row.departureTime)
      )
    }
    return finalResults
  }

  func probabilityForTargets(leftId: String, targets: [Transition], duration: TimeInterval? = nil, time: Date, knownEndTime: Bool = false, forcePrediction: Bool = false, minDistanceInMeters: Double? = nil, maxDistanceInMeters: Double? = nil) -> [(leftId: String, rightId: String, knownTransitions: Int, departureTime: Date, arrivalTime: Date, stayingP: Double, checkinP: Double, durationP: Double, dayP: Double, computedP: Double?)] {

    let searchSpace = 3600 * 18.0
    let searchTimes = getSearchTimes(time: time, searchSpace: searchSpace, increment: 15.0 * 60, knownEndTime: knownEndTime)

        // Count up all the transitions out of this Place
    let allTransitionsCount = targets.reduce(0) { $0.0 + $0.1.count }

    // We aren't going to worry about the day of week right now
    var useWeekday = false
    // check if we have enough information to start using Day of Week
    if allTransitionsCount > 5 {
      useWeekday = true
    }

    // Else, let's find some results...
    let useableDuration = duration ?? 0.0
    let resultMatrix = computeMatrix(leftId: leftId, targets: targets, times: searchTimes, duration: useableDuration)
    return calculateRankedProbabilities(targets: targets, matrix: resultMatrix, useWeekday: useWeekday, searchSpace: searchSpace, startTime: time, duration: duration)
  }

  func calculateRankedProbabilities(targets: [Transition], matrix: [(leftId: String, rightId: String, knownTransitions: Int, departureTime: Date, arrivalTime: Date, stayingP: Double, checkinP: Double, durationP: Double, dayP: Double, computedP: Double?)], useWeekday: Bool, searchSpace: TimeInterval, startTime: Date, duration: TimeInterval?) -> [(leftId: String, rightId: String, knownTransitions: Int, departureTime: Date, arrivalTime: Date, stayingP: Double, checkinP: Double, durationP: Double, dayP: Double, computedP: Double?)] {

    var results = matrix

    // p(R|L) = p(L|R) * p(R) / p(L)
    let pLR = targets.map { target -> (String, Double) in
      let tR = Double(transitionsSketch.visitationCountTo(rightId: target.rightId))
      let tLR = Double(target.count)
      return (target.rightId, tR / tLR)
    }
    
    let totalTransitions = targets.reduce(0) { $0.0 + $0.1.count }

    for i in 0..<results.count {
      let row = results[i]
      // time based penalty
      let penalty = 1.0 - (row.departureTime.timeIntervalSince(startTime) / (2 * searchSpace))

      var cP = row.durationP * Double(row.knownTransitions) / Double(totalTransitions)
      cP *= ((penalty + row.checkinP))
      if useWeekday { cP *= row.dayP }

//      // Bayes method, not showing great results
//      // p(L|R)
//      let plr = pLR.filter { $0.0 == row.rightId }.map { $0.1 }.first ?? 0.0
//
//      // p(R)
//      var pR = Double(row.knownTransitions) / Double(totalTransitions)
//      pR = pR * row.checkinP
//      if useWeekday { pR *= row.dayP }
//      if let _ = duration { // make sure we were using real Duration information
//        pR *= row.durationP
//      }
//
//      // p(L)
//      var pL = row.stayingP
//      pL = max(pL, DBL_MIN)
//
//      // p(R|L) = p(L|R) * p(R) / p(L)
//      let pRL = min(plr * pR / pL, 1.0) // super small stayingP can create 1+ probability...
      results[i].computedP = cP //pRL * penalty
    }

    return results.sorted(by: {$0.computedP! > $1.computedP! })
  }

  func computeMatrix(leftId: String, targets: [Transition], times: [Date], duration: TimeInterval, knownEndTime: Bool = false, forcePrediction: Bool = false, minDistanceInMeters: Double? = nil, maxDistanceInMeters: Double? = nil) -> [(leftId: String, rightId: String, knownTransitions: Int, departureTime: Date, arrivalTime: Date, stayingP: Double, checkinP: Double, durationP: Double, dayP: Double, computedP: Double?)] {
    // ensure we have any times to evaluate
    guard let firstTime = times.first else {
      return []
    }

    var results = [(leftId: String, rightId: String, knownTransitions: Int, departureTime: Date, arrivalTime: Date, stayingP: Double, checkinP: Double, durationP: Double, dayP: Double, computedP: Double?)]()

    for X in times {
      // Compute staying Prob, which is 0 if we have a knownEndTime
      let stayProb = stayingProbability(byAssociation: leftId, atTime: X)
      for target in targets {
        // Compute semi-Markov Probs
        let checkinTime = X.addingTimeInterval(target.between)
        let checkinProb = checkinProbability(byAssociation: target.rightId, atTime: checkinTime)

        var weekDayProb = 0.0
        if let daily = weekDaySketch.find(byAssociation: target.rightId) {
          let dayOfWeek = weekDaySketch.valueOf(checkinTime)
          // Setting withWindow = 0 should just give us plain old PDF
          weekDayProb = daily.probWindow(dayOfWeek, withWindow: 0, isCentered: true)
        }

        var durProb = 0.0
        if let dur = durationsSketch.find(byAssociation: target.id) {
          let curDur = duration + X.timeIntervalSince(firstTime)
          // We use CDF here because we want prob of being there for *any*
          // amount of time from 0 to curDur minutes
          durProb = dur.probWindow(curDur, withWindow: 60.0 * 15, isCentered: true)
        }

        results.append((
          leftId: leftId,
          rightId: target.rightId,
          knownTransitions: target.count,
          departureTime: X,
          arrivalTime: checkinTime,
          stayingP: stayProb,
          checkinP: checkinProb,
          durationP: durProb,
          dayP: weekDayProb,
          computedP: nil))
      }
    }
    return results
  }

  func getSearchTimes(time: Date, searchSpace: TimeInterval = 3600.0 * 18, increment: TimeInterval = 15.0 * 60, knownEndTime: Bool = false) -> [Date] {
    // This method is (kind of) equivalent to a Viterbi Forward Algorithm!
    // That means there should be some ways to make this more efficient in the future...
    var time = time
    if knownEndTime == false {
      time = roundTimeUpToWhole(time)
      var current = time
      var results = [Date]()
      while current < time.addingTimeInterval(searchSpace) {
        results.append(current)
        current += increment
      }
      return results
    }
    return [time]
  }


  func getTargets(leftId: String, minDistanceInMeters: Double? = nil, maxDistanceInMeters: Double? = nil) -> [Transition] {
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
    return targets
  }

  func getTargetsFromUnknown(leftId: String, minDistanceInMeters: Double? = nil, maxDistanceInMeters: Double? = nil) -> [Transition] {
    if let place = placesSketch.find(byId: leftId) {
      let location = CLLocationCoordinate2DMake(place.median[1], place.median[0])
      return getTargetsFromPoint(leftId: leftId, location: location, minDistanceInMeters: minDistanceInMeters, maxDistanceInMeters: maxDistanceInMeters)
    }
    return [Transition]()
  }

  func getTargetsFromPoint(leftId: String, location: CLLocationCoordinate2D, minDistanceInMeters: Double? = nil, maxDistanceInMeters: Double? = nil) -> [Transition] {
    var results = [Transition]()
    let point = [ location.longitude, location.latitude ]
    let neighborhood = placesSketch.getKNN(20, toPoint: point, minDistanceInMeters: minDistanceInMeters, maxDistanceInMeters: maxDistanceInMeters).filter{ $0.count > 10 }

    // make sure we are assessing enough information
    if neighborhood.count == 0 { return results }
    // count all observed transitions
    // collect each distinct inbound probability
    var targets = [(String, Double, Double)]()
    // for each neighbor in the neighborhood, find out where it usually goes
    for neighbor in neighborhood {
      // find all inbound trips to that neighbor
      for transition in transitionsSketch.queryFrom(leftId: neighbor.id) {
        if let rightPoint = placesSketch.find(byId: transition.rightId) {
          let transitionDistance = haversineDistance(pointA: point, pointB: rightPoint.median)
          // apply the distance filter to our transitions, ensure we aren't looking at coast to coast flights
          // this is also how we would change the prediction scope when a user is detected at an airport outbound
          let minD = minDistanceInMeters ?? DBL_MIN
          let maxD = maxDistanceInMeters ?? DBL_MAX
          if minD <= transitionDistance && transitionDistance <= maxD {
            if leftId != transition.rightId {
              let result = (transition.rightId, Double(transition.count), transition.between)
              if let idx = targets.index(where: { $0.0 == result.0 }) {
                targets[idx].1 += result.1
                // don't update .2 since the earlier one in a knn list will be closer to real place, targets[idx].2
              } else {
                targets.append(result)
              }
            }
          }
        }
      }
    }
    for target in targets { // convert target to Transition
      let id = transitionsSketch.getId(leftId: leftId, rightId: target.0)
      let v = Transition(leftId: leftId, rightId: target.0, value: 1.0, between: target.2, lastObserved: Date(), parentId: leftId, id: id)
      results.append(v)
    }
    return results
  }

  /* Predict the Prob of checking into a Place atTime  */
  func checkinProbability(byAssociation: String, atTime: Date) -> Double {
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
    return occProb
  }


  /* Calculate Prob that you'll stay at a Place at atTime */
  func stayingProbability(byAssociation: String, atTime: Date) -> Double {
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
    return occProb
  }



  /*
 
 
 
 
 
 
   Begin Old Methods

 
 
 
 
 
 
  */

  func nextFromMarkovOld(leftId: String, duration: TimeInterval? = nil, time: Date, knownEndTime: Bool = false, forcePrediction: Bool = false, minDistanceInMeters: Double? = nil, maxDistanceInMeters: Double? = nil) -> Array<MarkovPrediction>? {
    if let results = allNextFromMarkovOld(leftId: leftId, duration: duration, time: time, knownEndTime: knownEndTime, forcePrediction: forcePrediction, minDistanceInMeters: minDistanceInMeters, maxDistanceInMeters: maxDistanceInMeters), results.count > 0 {
      return [results[0]]
    }
    return nil
  }

  /* Predict the Prob of checking into a Place atTime  */
  func checkinProbabilityOld(byAssociation: String, atTime: Date, useWeekday: Bool = false) -> Double {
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
  func stayingProbabilityOld(byAssociation: String, atTime: Date, useWeekday: Bool = false) -> Double {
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

  func allNextFromMarkovOld(leftId: String, duration: TimeInterval? = nil, time: Date, knownEndTime: Bool = false, forcePrediction: Bool = false, minDistanceInMeters: Double? = nil, maxDistanceInMeters: Double? = nil) -> Array<MarkovPrediction>? {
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
      let stayProb = (knownEndTime ? 0.0 : stayingProbabilityOld(byAssociation: leftId, atTime: X))
      for target in targets {
        // Compute semi-Markov Probs
        let transProb = Double(target.count) / Double(allTransitionsCount)
        //let semiProb = transProb * durProb  // Overall semi-Markov Prob

        let checkinTime = X.addingTimeInterval(target.between)
        let checkinProb = checkinProbabilityOld(byAssociation: target.rightId, atTime: checkinTime, useWeekday: useWeekday)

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

    let finalResults = results.map { maxTarget in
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

