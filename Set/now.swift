//
//  now.swift
//  Set
//
//  Created by Andrew Hill on 1/31/17.
//  Copyright © 2017 Set. All rights reserved.
//

import Foundation

public struct SetTimePrediction {
  // Our best prediction
  let time: Date
  // Early side of our prediction
  let windowStart: Date
  // Late side of our prediction
  let windowEnd: Date
  // Our confidence that this will happen
  let confidence: Double
  init(time: Date, windowStart: Date, windowEnd: Date, confidence: Double) {
    self.time = time
    self.windowStart = windowStart
    self.windowEnd = windowEnd
    self.confidence = confidence
  }
}

public enum SetStateTimes {
  case unknown
  case past(start: Date, end: Date)
  case current(start: Date, end: SetTimePrediction)
  case future(start: SetTimePrediction, end: SetTimePrediction)
}

/// Used for the Now API
public struct SetNow {
  // a record for the API output time
  let timestamp: Date
  // The last seen place, possibly the current place
  var last: SetStateData?
  // The predicted next place
  var next: SetStateData?
  
  init(timestamp: Date, last: SetStateData? = nil, next: SetStateData? = nil){
    self.timestamp = timestamp
    self.last = last
    self.next = next
  }
}

/// Used for the Now API
public struct SetStateData {
  // latitude, longitude
  let location: (longitude: Double, latitude: Double)
  // If we have a label for the place, this is where it goes
  let label: String?
  // Enum of start, end or predicted start predicted end of this state
  let times: SetStateTimes
  
  init(location: (longitude: Double, latitude: Double), times: SetStateTimes, label: String? = nil) {
    self.location = location
    self.times = times
    self.label = label
  }
}

public extension SetSDK {
  public func getNow() -> SetNow? {
    let timestamp = Date()
    let calendar = Calendar.current
    var last: SetStateData?
    var next: SetStateData?
    if let lastKnownState = checkOutIn.lastKnownState {
      if let lastKnownPlace = placesSketch.places.filter({$0.id == lastKnownState.id}).first {
        
        var stateTimes: SetStateTimes = .past(
              start:  lastKnownState.start,
              end:    lastKnownState.end
        )
        // this method should be improved when point data allows us to check a user out of a State
        // right now, the best method is just to see if we have information very recently
        // and if so, assume that means the user is still there
        // filter by 5 minutes
        if lastKnownState.end.timeIntervalSinceNow < 60 * 5.0 {
          // figure our our predicted End time
          var knownDurations = [Double]()
          var knownVariance = [Double]()
          for transition in transitionsSketch.queryFrom(leftId: lastKnownState.id!) {
            if let duration = durationsSketch.find(byId: transition.id) {
              knownDurations.append(duration.mean!)
              knownVariance.append(duration.variance!)
            }
          }
          let meanDuration = knownDurations.reduce(0, +) / Double(knownDurations.count)
          let meanVariance = meanVariance.reduce(0, +)   / Double(meanVariance.count)
          let endTime = calendar.date(byAdding: .second, value: 5, to: startDate)
          let end = SetTimePrediction(
            time: Date(),
            windowStart: Date(),
            windowEnd: Date(),
            confidence: 0.95
          )
          stateTimes = .current(
                              start: lastKnownState.start,
                              end: end)
        }
        // Create our Last state object
        last = SetStateData(
          location: (longitude: lastKnownPlace.median[0], latitude: lastKnownPlace.median[1]),
          times: stateTimes,
          label: nil
        )
      }
    }
    return SetNow(timestamp: timestamp, last: last, next: next)
  }
}
