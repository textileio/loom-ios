import Foundation
import CoreLocation

struct ModelMatrixRow {

  var leftId: String
  var rightId: String
  var knownTransitions: Int
  var transitionRatio: Double
  var departureTime: Date
  var arrivalTime: Date

  var leftCheckinP: Double
  var leftCheckoutP: Double
  var leftOccurrenceP: Double
  var leftWeekdayP: Double

  var rightCheckinP: Double
  var rightCheckoutP: Double
  var rightOccurrenceP: Double
  var rightWeekdayP: Double
  var rightObservations: Int

  var durationP: Double
  var timePenalty: Double

  var computedP: Double?

  init(leftId: String, rightId: String, knownTransitions: Int, transitionRatio: Double, departureTime: Date, arrivalTime: Date, leftCheckinP: Double, leftCheckoutP: Double, leftOccurrenceP: Double, leftWeekdayP: Double, rightCheckinP: Double, rightCheckoutP: Double, rightOccurrenceP: Double, rightWeekdayP: Double, rightObservations:Int, durationP: Double, timePenalty: Double, computedP: Double?) {
    self.leftId = leftId
    self.rightId = rightId
    self.knownTransitions = knownTransitions
    self.transitionRatio = transitionRatio
    self.departureTime = departureTime
    self.arrivalTime = arrivalTime

    self.leftCheckinP = leftCheckinP
    self.leftCheckoutP = leftCheckoutP
    self.leftOccurrenceP = leftOccurrenceP
    self.leftWeekdayP = leftWeekdayP

    self.rightCheckinP = rightCheckinP
    self.rightCheckoutP = rightCheckoutP
    self.rightOccurrenceP = rightOccurrenceP
    self.rightWeekdayP = rightWeekdayP
    self.rightObservations = rightObservations

    self.durationP = durationP
    self.timePenalty = timePenalty
    self.computedP = computedP
  }

  var rightTemporalP: Double {
    return (self.rightCheckinP + self.rightOccurrenceP - self.rightCheckoutP) / 2.0
  }

  var leftTemporalP: Double {
    return (self.leftOccurrenceP + (1 - self.leftCheckoutP)) / 2.0
  }
}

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

  func allNextFromMarkovPoint(location: CLLocationCoordinate2D, duration: TimeInterval? = nil, time: Date, knownEndTime: Bool = false, forcePrediction: Bool = false, minDistanceInMeters: Double? = nil, maxDistanceInMeters: Double? = nil) -> [MarkovPrediction] {

    // First, see if the point should actually be considered a known Place
    var leftId = "location"
    if let parent = placesSketch.getPlaceForPoint(toPoint: [location.longitude, location.latitude], toleranceInMeters: 100) {
      leftId = parent.id
      // If we know the place, lets see if we have information about dwell duration
      var duration = duration
      if duration == nil {
        let window: TimeInterval = 10.0 * 60
        if let known = checkOutIn.lastKnownState.value, known.start < time && time < known.end + window {
          duration = time.timeIntervalSince(known.start)
        } else if let uncertain = checkOutIn.uncertainState.value, uncertain.start < time && time < uncertain.end + window {
          duration = time.timeIntervalSince(uncertain.start)
        }
      }

      // run the prediction from the known location
      return allNextFromMarkov(leftId: leftId, duration: duration, time: time, knownEndTime: knownEndTime, forcePrediction: forcePrediction, minDistanceInMeters: minDistanceInMeters, maxDistanceInMeters: maxDistanceInMeters)
    }

    // if no known location was found, run the prediction from the neighborhood of the pure coordinates
    let searchTargets = getTargetsFromPoint(leftId: leftId, location: location, minDistanceInMeters: minDistanceInMeters, maxDistanceInMeters: maxDistanceInMeters)

    let rankedResults = probabilityForTargets(leftId: leftId, targets: searchTargets, duration: duration, time: time, fromUnknown: true, knownEndTime: knownEndTime, forcePrediction: forcePrediction, minDistanceInMeters: minDistanceInMeters, maxDistanceInMeters: maxDistanceInMeters)

    return bestByUniqueTarget(matrix: rankedResults, filter: 0.0)
  }

  func nextFromMarkov(leftId: String, duration: TimeInterval? = nil, time: Date, knownEndTime: Bool = false, forcePrediction: Bool = false, minDistanceInMeters: Double? = nil, maxDistanceInMeters: Double? = nil) -> [MarkovPrediction] {
    
    let results = allNextFromMarkov(leftId: leftId, duration: duration, time: time, knownEndTime: knownEndTime, forcePrediction: forcePrediction, minDistanceInMeters: minDistanceInMeters, maxDistanceInMeters: maxDistanceInMeters)
    if results.count > 0 {
      return [results[0]]
    }
    return results
  }
  
  func allNextFromMarkov(leftId: String, duration: TimeInterval? = nil, time: Date, knownEndTime: Bool = false, forcePrediction: Bool = false, minDistanceInMeters: Double? = nil, maxDistanceInMeters: Double? = nil) -> [MarkovPrediction] {

    var fromUnknown = false
    let connectionThreshold = 3 // could be increased in the future
    var searchTargets = getTargets(leftId: leftId, minDistanceInMeters: minDistanceInMeters, maxDistanceInMeters: maxDistanceInMeters)

    let totalTargetData = searchTargets.reduce(0, { $0.0 + $0.1.count })

    if totalTargetData < connectionThreshold {
      var maxD = 25000.0 // 25km search default for fromUnknown
      if let md = maxDistanceInMeters { maxD = md }
      let newTargets = getTargetsFromUnknown(leftId: leftId, minDistanceInMeters: minDistanceInMeters, maxDistanceInMeters: maxDistanceInMeters, maxNeighborInMeters: maxD)
      if newTargets.reduce(0, { $0.0 + $0.1.count }) > totalTargetData {
        searchTargets = newTargets
        fromUnknown = true
      }
    }

    let rankedResults = probabilityForTargets(leftId: leftId, targets: searchTargets, duration: duration, time: time, fromUnknown: fromUnknown, knownEndTime: knownEndTime, forcePrediction: forcePrediction, minDistanceInMeters: minDistanceInMeters, maxDistanceInMeters: maxDistanceInMeters)

    return bestByUniqueTarget(matrix: rankedResults, filter: 0.0)
  }

  func bestByUniqueTarget( matrix rankedResults: [ModelMatrixRow], filter: Double? = nil) -> [MarkovPrediction] {
    var rankedResults = rankedResults
    var uniqueTargets = Set(rankedResults.map { $0.rightId })
    // handy statement for manual debugs...
    //print("==== ")
    //for result in rankedResults {
    //  print(
    //    result.rightId,
    //    result.knownTransitions,
    //    result.transitionRatio,
    //    result.departureTime,
    //    result.arrivalTime,
    //    result.leftCheckinP,
    //    result.leftCheckoutP,
    //    result.leftOccurrenceP,
    //    result.leftWeekdayP,
    //    result.rightCheckinP,
    //    result.rightCheckoutP,
    //    result.rightOccurrenceP,
    //    result.rightWeekdayP,
    //    result.durationP,
    //    result.timePenalty,
    //    result.computedP)
    //}
    //print(" ====")
    var finalResults = [MarkovPrediction]()
    while uniqueTargets.count > 0 && rankedResults.count > 0 {
      // find the highest ranked result for a target we haven't recorded yet
      var row = rankedResults.removeFirst()
      while !uniqueTargets.contains(row.rightId) {
        row = rankedResults.removeFirst()
      }
      // remove it from available targets
      uniqueTargets.remove(at: uniqueTargets.index(of: row.rightId)!)
      let pRL = row.computedP ?? 0.0
      if let filter = filter {
        if pRL > filter && row.rightTemporalP > filter {
          finalResults.append(
            MarkovPrediction(leftId: row.leftId,
                             rightId: row.rightId,
                             arrival: SetTimePrediction(
                              row.arrivalTime,
                              confidence: row.rightTemporalP),
                             probability: pRL,
                             leftEnd: row.departureTime)
          )
        }
      } else {
        finalResults.append(
          MarkovPrediction(leftId: row.leftId,
                           rightId: row.rightId,
                           arrival: SetTimePrediction(
                            row.arrivalTime,
                            confidence: row.rightTemporalP),
                           probability: pRL,
                           leftEnd: row.departureTime)
        )
      }
    }
    return finalResults
  }

  func probabilityForTargets(leftId: String, targets: [Transition], duration: TimeInterval? = nil, time: Date, fromUnknown: Bool, knownEndTime: Bool = false, forcePrediction: Bool = false, minDistanceInMeters: Double? = nil, maxDistanceInMeters: Double? = nil) -> [ModelMatrixRow] {

    let searchSpace = 3600 * 18.0
    let searchTimes = getSearchTimes(time: time, searchSpace: searchSpace, increment: 15.0 * 60, knownEndTime: knownEndTime)

        // Count up all the transitions out of this Place
    let allTransitionsCount = targets.reduce(0) { $0.0 + $0.1.count }

    // We aren't going to worry about the day of week right now
    var useWeekday = false
    // check if we have enough information to start using Day of Week
    if allTransitionsCount > 8 {
      useWeekday = true
    }

    // Else, let's find some results...
    let useableDuration = duration ?? 0.0
    let resultMatrix = computeMatrix(leftId: leftId, targets: targets, transitionCount: allTransitionsCount, times: searchTimes, duration: useableDuration)
    let topProbs = calculateRankedProbabilities(targets: targets, matrix: resultMatrix, useWeekday: useWeekday, fromUnknown: fromUnknown, searchSpace: searchSpace, startTime: time, duration: duration)

    print(
      "leftId,",
      "rightId,",
      "departureTime,",
      "arrivalTime,",
      "timePenalty,",
      "leftCheckoutP,",
      "leftOccurrenceP,",
      "leftP,",
      "rightCheckinP,",
      "rightOccurrenceP,",
      "rightCheckoutP,",
      "rightP,",
      "rightWeekdayP,",
      "rightObservations,",
      "useWeekday,",
      "transitionRatio,",
      "durationP,",
      "transP,",
      "computedP"
    )
    for row in topProbs {
      print(
        row.leftId, ",",
        row.rightId, ",",
        row.departureTime, ",",
        row.arrivalTime, ",",
        row.timePenalty, ",",
        row.leftCheckoutP, ",",
        row.leftOccurrenceP, ",",
        ((1 - row.leftCheckoutP) + row.leftOccurrenceP) / 2.0, ",",
        row.rightCheckinP, ",",
        row.rightOccurrenceP, ",",
        row.rightCheckoutP, ",",
        (row.rightCheckinP + row.rightOccurrenceP + (1 - row.rightCheckoutP)), ",",
        row.rightWeekdayP, ",",
        row.rightObservations, ",",
        useWeekday, ",",
        row.transitionRatio, ",",
        row.durationP, ",",
        row.transitionRatio * (0.8 + (0.2 * row.durationP)), ",",
        row.computedP
      )
    }
    return topProbs
  }

  func calculateRankedProbabilities(targets: [Transition], matrix: [ModelMatrixRow], useWeekday: Bool, fromUnknown: Bool, searchSpace: TimeInterval, startTime: Date, duration: TimeInterval?) -> [ModelMatrixRow] {

    var results = matrix

    let maxChangeP = results.map{ max($0.leftCheckoutP, $0.rightCheckinP) }.max() ?? 1.0
    let maxOccurrenceP = results.map{ max((1 - $0.leftOccurrenceP), $0.rightOccurrenceP) }.max() ?? 1.0
    for i in 0..<results.count {
      let row = results[i]

      // p(R|L) = p(L|R) * p(R) / p(L)
      var cP = 0.0
      if fromUnknown { // calculate destination likelihood given that this is an unknown
        let likelihoodOfStaying = ((1 - row.leftCheckoutP) + row.leftOccurrenceP) / 2.0
        var likelihoodOfArriving = (row.rightCheckinP + row.rightOccurrenceP + (1 - row.rightCheckoutP))
        var rightDenom = 3.0
        if useWeekday {
          likelihoodOfArriving *= max(min(row.rightWeekdayP, 1.0), 0.1)
          rightDenom += 0
        }
        likelihoodOfArriving /= rightDenom
        let weight = Double(min(row.rightObservations, 7)) / 7.0
        cP = weight * min((likelihoodOfArriving) * row.transitionRatio / max(likelihoodOfStaying, 0.01), 1.0)
      } else { // calculate likelihood from a known
        let changeProbability = (row.leftCheckoutP * row.rightCheckinP) / pow(maxChangeP, 2)
        let occurrentProbability = (row.rightOccurrenceP * (1 - row.leftOccurrenceP)) / pow(maxOccurrenceP, 2)
        let markov = row.transitionRatio * (0.4 + (0.4 * row.durationP)) //* row.timePenalty
        cP = max(changeProbability * occurrentProbability * markov, 0.0)
        if useWeekday {
          cP *= max(min(row.rightWeekdayP, 1.0), 0.1)
        }
        let weight = Double(min(row.rightObservations, 7)) / 7.0
        cP *= weight
      }
      results[i].computedP = cP //pRL * penalty
    }

    return results.sorted(by: {$0.computedP! > $1.computedP! })
  }

  func computeMatrix(leftId: String, targets: [Transition], transitionCount totalTransitions: Int, times: [Date], duration: TimeInterval, knownEndTime: Bool = false, forcePrediction: Bool = false, minDistanceInMeters: Double? = nil, maxDistanceInMeters: Double? = nil) -> [ModelMatrixRow] {
    // ensure we have any times to evaluate
    guard let firstTime = times.first else {
      return []
    }

    var results = [ModelMatrixRow]()

    for X in times {
      // Compute staying Prob, which is 0 if we have a knownEndTime
      let leftPs = placeProbabilities(byAssociation: leftId, atTime: X)
      // break right now if no good information
      if leftPs.occurrenceP > 0.9 {
        continue
      }
      for target in targets {
        // Compute semi-Markov Probs
        let checkinTime = X.addingTimeInterval(target.between)

        let rightPs = placeProbabilities(byAssociation: target.rightId, atTime: checkinTime)

        // break right now if no good information
        if rightPs.occurrenceP == 0.0 {
          continue
        }

        var durProb = 0.0
        if let dur = durationsSketch.find(byAssociation: target.id) {
          let curDur = duration + X.timeIntervalSince(firstTime)
          // We use CDF here because we want prob of being there for *any*
          // amount of time from 0 to curDur minutes
          durProb = dur.probWindow(curDur, withWindow: 60.0 * 15, isCentered: false)
        }

        results.append(ModelMatrixRow(
          leftId: leftId,
          rightId: target.rightId,
          knownTransitions: target.count,
          transitionRatio: Double(target.count) / Double(totalTransitions),
          departureTime: X,
          arrivalTime: checkinTime,

          leftCheckinP: leftPs.checkinP,
          leftCheckoutP: leftPs.checkoutP,
          leftOccurrenceP: leftPs.occurrenceP,
          leftWeekdayP: leftPs.weekdayP,

          rightCheckinP: rightPs.checkinP,
          rightCheckoutP: rightPs.checkoutP,
          rightOccurrenceP: rightPs.occurrenceP,
          rightWeekdayP: rightPs.weekdayP,
          rightObservations: rightPs.observations,

          durationP: durProb,
          timePenalty: 1.0 - (X.timeIntervalSince(firstTime) / (24.0 * 60.0 * 60)),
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
      let maxD = maxDistanceInMeters ?? Double.greatestFiniteMagnitude
      let minD = minDistanceInMeters ?? Double.leastNormalMagnitude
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

  func getTargetsFromUnknown(leftId: String, minDistanceInMeters: Double? = nil, maxDistanceInMeters: Double? = nil, maxNeighborInMeters: Double? = nil) -> [Transition] {
    if let place = placesSketch.find(byId: leftId) {
      let location = CLLocationCoordinate2DMake(place.median[1], place.median[0])
      return getTargetsFromPoint(leftId: leftId, location: location, minDistanceInMeters: minDistanceInMeters, maxDistanceInMeters: maxDistanceInMeters, maxNeighborInMeters: maxNeighborInMeters)
    }
    return [Transition]()
  }

  func getTargetsFromPoint(leftId: String, location: CLLocationCoordinate2D, minDistanceInMeters: Double? = nil, maxDistanceInMeters: Double? = nil, maxNeighborInMeters: Double? = 25000) -> [Transition] {
    var results = [Transition]()
    let point = [ location.longitude, location.latitude ]
    let neighborhood = placesSketch.getKNN(10, toPoint: point, maxDistanceInMeters: maxNeighborInMeters, minMass: 3)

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
          let minD = minDistanceInMeters ?? Double.leastNormalMagnitude
          let maxD = maxDistanceInMeters ?? Double.greatestFiniteMagnitude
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
      v.count = Int(target.1)
      results.append(v)
    }
    return results
  }

  /* Predict the Prob of checking into a Place atTime  */
  func placeProbabilities(byAssociation: String, atTime: Date) -> (observations: Int, occurrenceP: Double, checkinP: Double, checkoutP: Double, weekdayP: Double) {
    var occProb = 0.0
    // First find Prob of just being there *at all*
    if let occ = occurrencesSketch.find(byAssociation: byAssociation) {
      let X = occurrencesSketch.valueOf(atTime, withOffset: occ.offset)
      if occ.domainMin < 15.0 * 60 && 85500.0 < occ.domainMax {
        // histogram has enough data to do withWrap
        occProb = occ.probWindow(X, withWindow: 60.0 * 48, isCentered: true, withWrap: true)
      } else if X < occ.domainMin || X > occ.domainMax {
        occProb = 0.0
      } else {
        occProb = occ.probWindow(X, withWindow: 60.0 * 48, isCentered: true, withWrap: false)
      }
    }

    var cinProb = 0.0
    var seen = 0
    if let cin = checkInSketch.find(byAssociation: byAssociation) {
      seen = cin.count
      // check that we have ever seen evidence of a checkin near this time.
      // if only 1 checkin ever, it will create a 30min window at least
      let X = checkInSketch.valueOf(atTime, withOffset: cin.offset)
      if X < cin.domainMin || X > cin.domainMax {
        cinProb = 0.0
      } else {
        cinProb = cin.probWindow(X, withWindow: 60.0 * 20, isCentered: true, withWrap: false)
      }
      // Adjust cinProb 'up' if we have a high probability of checkin within
      // a ~15 minut window. This is different from our staying probability
      // calculation below, where we adjust 'down' using 1 - coutProb
      // probability...
    }

    var cotProb = 0.0
    if let cot = checkOutSketch.find(byAssociation: byAssociation) {
      // check that we have ever seen evidence of a checkin near this time.
      // if only 1 checkin ever, it will create a 30min window at least
      let X = checkOutSketch.valueOf(atTime, withOffset: cot.offset)
      if X < cot.domainMin || X > cot.domainMax {
        cotProb = 0.0
      } else {
        cotProb = cot.probWindow(X, withWindow: 60.0 * 20, isCentered: true, withWrap: false)
      }
      // Adjust cinProb 'up' if we have a high probability of checkin within
      // a ~15 minut window. This is different from our staying probability
      // calculation below, where we adjust 'down' using 1 - coutProb
      // probability...
    }

    var weekDayProb = 0.1
    if let daily = weekDaySketch.find(byAssociation: byAssociation) {
      let dayOfWeek = weekDaySketch.valueOf(atTime, withOffset: daily.offset)
      if dayOfWeek < daily.domainMin || dayOfWeek > daily.domainMax {
        weekDayProb = 0.05
      } else {
        // Setting withWindow = 0 should just give us plain old PDF
        weekDayProb = max(daily.probWindow(dayOfWeek, withWindow: 1.0, isCentered: true, withWrap: false), 0.05)
      }
    }
    return (observations: seen, occurrenceP: occProb, checkinP: cinProb, checkoutP: cotProb, weekdayP: weekDayProb)
  }
}

