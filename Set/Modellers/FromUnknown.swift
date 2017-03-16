import Foundation
import CoreLocation
import Sketches

extension SetSDK {
  
  /* Predict the Prob of checking into a Place atTime  */
  func checkinProbabilityFromUnknown(byAssociation: String, atTime: Date, useWeekday: Bool = false) -> Double {
    var occProb = 0.0
    var X = occurrencesSketch.valueOf(atTime)
    // First find Prob of just being there *at all*
    if let occ = occurrencesSketch.find(byAssociation: byAssociation) {
      if X < occ.domainMin || X > occ.domainMax {
        return 0.0
      }
      occProb = occ.probWindow(X, withWindow: 60.0 * 15, isCentered: true)
    }

    if let cin = checkInSketch.find(byAssociation: byAssociation) {
      // check that we have ever seen evidence of a checkin near this time.
      // if only 1 checkin ever, it will create a 30min window at least
      let window = max(60.0 * 30, cin.domainMax - cin.domainMin)
      X = checkInSketch.valueOf(atTime)
      if X > cin.domainMax + window {
        return 0.0
      }
    }

    if useWeekday {
      var weekProb = 0.0
      X = weekDaySketch.valueOf(atTime)
      if let daily = weekDaySketch.find(byAssociation: byAssociation) {
        // Setting withWindow = 0 should just give us plain old PDF
        weekProb = daily.probWindow(X, withWindow: 1, isCentered: true)
        if weekProb == 0.0 {
          return 0.0
        }
      }
      occProb *= weekProb
    }
    return occProb
  }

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

  func nextFromUnknown(leftId: String, time: Date, knownEndTime: Bool = false) -> FromUnknownPrediction? {
    if let next = allNextFromUnknown(leftId: leftId, time: time, knownEndTime: knownEndTime), next.count > 0 {
      return next[0]
    }
    return nil
  }

  func allNextFromUnknown(leftId: String, time: Date, knownEndTime: Bool = false) -> [FromUnknownPrediction]? {
    // Make sure we are talking about a known place
    if let place = placesSketch.find(byId: leftId) {
      return allNextFromPoint(point: CLLocationCoordinate2D(latitude: place.median[1], longitude: place.median[0]), time: time, knownEndTime: knownEndTime, leftId: leftId)
    }
    return nil
  }

  func allNextFromPoint(point: CLLocationCoordinate2D, time: Date, knownEndTime: Bool = false, minDistanceInMeters: Double? = nil, maxDistanceInMeters: Double? = 20000,  leftId: String? = nil) -> [FromUnknownPrediction]? {
    // if we are certain about the end-time, just use it as such
    var time = time
    if knownEndTime == false {
      time = roundTimeUpToWhole(time)
    }

    // Grab the neighborhood of the current location
    let center = [point.longitude, point.latitude]
    let neighborhood = placesSketch.getKNN(30, toPoint: center, minDistanceInMeters: minDistanceInMeters, maxDistanceInMeters: maxDistanceInMeters).filter{ $0.count > 10 }
//    if let id = leftId {
//      neighborhood = neighborhood.filter { $0.id != id }
//    }

    // make sure we are assessing enough information
    if neighborhood.count < 1 { return nil }
    // count all observed transitions
    var allTransitionsCount = 0
    // collect each distinct inbound probability
    var targets = [(String, Double, Double)]()
    // for each neighbor in the neighborhood, find out where it usually goes
    for neighbor in neighborhood {
      // find all inbound trips to that neighbor
      for transition in transitionsSketch.queryFrom(leftId: neighbor.id) {
        if let rightPoint = placesSketch.find(byId: transition.rightId) {
          let transitionDistance = haversineDistance(pointA: [point.longitude, point.latitude], pointB: rightPoint.median)
          print(transitionDistance)
          // apply the distance filter to our transitions, ensure we aren't looking at coast to coast flights
          // this is also how we would change the prediction scope when a user is detected at an airport outbound
          let minD = minDistanceInMeters ?? DBL_MIN
          let maxD = maxDistanceInMeters ?? DBL_MAX
          if minD < transitionDistance && transitionDistance < maxD {
            if leftId == nil || leftId != transition.rightId {
              allTransitionsCount += transition.count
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
    var useWeekday = false

    // remove all places with less than N previously observed transtions
    if let maxTarget = targets.max (by: { a, b in a.1 < b.1 }) {
      let filteredTargets = targets.filter{ $0.1 >= (maxTarget.1 / 10.0) }
      // only use the filter if it leaves us with some information
      targets = filteredTargets
    }

    for target in targets {
      print (target.0, target.1, target.2)
    }
    if allTransitionsCount > 5 {
      useWeekday = true
    }
    // each step forward
    let interval: TimeInterval = 15.0 * 60.0 // 15 minutes
    // we'll search forward in time to find the right exit time from the known location
    var searchSpace: TimeInterval = 3600.0 * 18 // 18 hours
    // Unless we know the end-time, in which case just search the first window
    if knownEndTime {
      searchSpace = interval // 15 minutes
    }
    // the max time we'll search
    var top = time
    if knownEndTime == false {
      top = time.addingTimeInterval(searchSpace)
    }
    // get the total mass we've seen
    let totalMass = placesSketch.places.reduce(0) { $0.0 + $0.1.mass }
    // get the first time we'll evaluate
    var X = time
    // count up all probability we've seen so far
    var totalProb = 0.0
    // a container to aggregate results
    var results = [(id: String, rawProb: Double, timeProb: Double, finalTime: Date, between: TimeInterval, sortProb: Double)]()
    // start looping forward in time. if we know the end-time, this will only fire once
    while X <= top {
      // now loop through each possible target, and find its probability at time X
      for target in targets {
        // transition probability is this-observed / total-observed
        let transProb = target.1 / Double(allTransitionsCount)

        // this is tempor probability of the target at time X
        let checkinProb = checkinProbabilityFromUnknown(byAssociation: target.0, atTime: X, useWeekday: useWeekday)
        print(target.0, checkinProb)
        // get our mass ratio
        var massRatio = 0.0
        if let place = placesSketch.find(byId: target.0) {
          massRatio = place.mass / totalMass
        }
        
        // if mass isn't teeny and temporal probabilyt of new place is higher than staying
        if massRatio > 0.001 {
          // our raw probability will just be transitions weighted by mass
          let prob = ((transProb + massRatio) / 2.0)
          // our time probability is the diff between going and staying
          let timeProb = checkinProb
          // we create a time penalty, since we don't want encourage long times
          var timePenalty = 1.0 - (X.timeIntervalSince(time) / (3600.0 * 24))
          // we have a hard cap of 12 hours, and then the penalty is 100%
          if X.timeIntervalSince(time) / 3600.0 > 12 { timePenalty = 0.0 }
          // sort prob allows a target to differ over time. raw prob will be the same always, so we add its timeProb which will go up and down. we then penalize for very long times
          let sortProb = (prob + timeProb) * timePenalty
          // create our new Result tuple
          let newResult = (id: target.0,
                           rawProb: prob,
                           timeProb: timeProb,
                           finalTime: X,
                           between: target.2, // avg time spent in transition
                           sortProb: sortProb
                          )
          // if we have a best prediction for this target, update it or throw out
          if let idx = results.index(where: { $0.id == newResult.id }) {
            // we use the weighted sortProb to pick the winner (see above)
            if results[idx].sortProb < newResult.sortProb {
              results[idx] = newResult
            }
          } else {
            results.append(newResult)
          }
        }
      }
      // go to the next step
      X = X.addingTimeInterval(interval)
    }
    // filter all results for non-0
    // sort by our sorting probabilty
    results = results
      .filter{ $0.rawProb > 0.0 }
      .sorted(by: { $0.0.sortProb > $0.1.sortProb })
    totalProb += results.reduce(0) { $0.0 + $0.1.sortProb }
    // tempted to try sortProb / totalProb for the final probability, but need to test

    // A mechanism to stop over-reporting probabilities at the start of the app
    let informationRatio = min(Double(allTransitionsCount) / 1000.0, 1.0)

    let finalResults = results.map { maxTarget in
      FromUnknownPrediction(leftId: leftId,
                            rightId: maxTarget.id,
                            arrival: SetTimePrediction(
                            maxTarget.finalTime.addingTimeInterval(maxTarget.between),
                            confidence: informationRatio * maxTarget.timeProb),
                            probability: informationRatio * maxTarget.sortProb / totalProb,
                            leftEnd: maxTarget.finalTime)
    }
    return finalResults
  }
}
