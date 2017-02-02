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
    // To store the the duration in seconds of the last known place
    var currentDuration = 0.0
    var likelyDuration = 0.0
    if let lastKnownState = checkOutIn.lastKnownState {
      if let lastKnownPlace = placesSketch.places.filter({$0.id == lastKnownState.id}).first {
        // Calculate the duration in seconds of the last known place
        currentDuration = lastKnownState.end.timeIntervalSince1970 - lastKnownState.start.timeIntervalSince1970
        // for now, the best information we have about likely duration is from current duration
        likelyDuration = currentDuration
        
        // Default state assums that we have already left the lastKnownState
        var stateTimes: SetStateTimes = .past(
              start:  lastKnownState.start,
              end:    lastKnownState.end
        )
        // this method should be improved when point data allows us to check a user out of a State
        // right now, the best method is just to see if we have information very recently
        // and if so, assume that means the user is still there
        // filter by 5 minutes
        if lastKnownState.end.timeIntervalSinceNow < 60 * 5.0 {
          let duration = lastKnownState.end.timeIntervalSince1970 - lastKnownState.start.timeIntervalSince1970
          let endPrediction = predictStateEnd(leftId: lastKnownState.id!, date: lastKnownState.end, duration: duration)
          let window: TimeInterval = 300
          // Create our end object
          let end = SetTimePrediction(
            time: endPrediction.end,
            windowStart: endPrediction.end - window,
            windowEnd: endPrediction.end + window,
            confidence: 0.95
          )
          stateTimes = .current(
            start: lastKnownState.start,
            end: end)
          likelyDuration = endPrediction.end.timeIntervalSince1970 - lastKnownState.start.timeIntervalSince1970
        } else {
          // we have never been to the current place before...
          // we should sample other similar places to find the probable duration
          stateTimes = .past(
            start: lastKnownState.start,
            end: lastKnownState.end)
          likelyDuration = lastKnownState.end.timeIntervalSince1970 - lastKnownState.start.timeIntervalSince1970
        }
        // Create our Last state object
        last = SetStateData(
          location: (longitude: lastKnownPlace.median[0], latitude: lastKnownPlace.median[1]),
          times: stateTimes,
          label: nil
        )
        // Grab a prediction from Markov
        let prediction = Markov(transitions: transitionsSketch, durations: durationsSketch)
          .next(leftId: lastKnownPlace.id, duration: likelyDuration, extendableDuration: false)
        // Create our Last state object
        next = SetStateData(
          location: (0.0, 0.0),
          times: .unknown,
          label: nil
        )
        if let nextPlace = placesSketch.places.filter({$0.id == prediction.rightId}).first {
          let nextTimes: SetStateTimes = .past(
            start: timestamp,
            end: timestamp)
        
          next = SetStateData(
            location: (longitude: nextPlace.median[0], latitude: nextPlace.median[1]),
            times: nextTimes,
            label: nil
          )
        }
      }
    }
    return SetNow(timestamp: timestamp, last: last, next: next)
  }
}

