import Foundation
import UIKit

internal struct FeatureGenerator {

  static func activityState(name: String) -> SetFeature? {

    // TODO: let's discuss how to do this with LocationState
    // Issue #177

//    let currentActivity = SetSDK.instance.location.value?.activityType
//    guard let activity = currentActivity else { return nil }
//    let vector = activity.encode()
//
//    return SetFeature(name: name,
//                      created: Date(),
//                      header: ["stationary", "walking", "running", "auto", "cycling"],
//                      values: vector,
//                      vector: vector,
//                      version: 1)
    return nil
  }

  /**
   Returns two wide 1-hot if app is currently open
   - returns: [Double] 2 count in size. First element is active = 1.0 vs background = 0.0.
   second element is a catch for possible state of .inactive
   e.g. [1.0, 0.0] indicates that the app is in the foreground
   almost every case should simply track the first value.
   */
  static func appInForeground(name: String) -> SetFeature? {
    // we can update this function in the future to be driven by app foregrounding event listener
    let state: UIApplicationState = UIApplication.shared.applicationState
    var firstValue = 0.0 // active = 1.0, background = 0.0
    var secondValue = 0.0 // inactive = 1.0, all else = 0.0
    if state == .active {
      firstValue = 1.0
    } else if state == .inactive {
      secondValue = 1.0
    }
    return SetFeature(name: name,
                      created: Date(),
                      header: ["appInForeground"],
                      values: [firstValue, secondValue],
                      vector: [firstValue, secondValue],
                      version: 1)
  }

  /**
   Categorical feature that encodes if a user has arrived earlier, as usual, or later than usual
   - returns: [Double] 3 count in size, where [1.0, 0.0, 0.0] indicates that the user arrived at a place
   earlier than normal, with normal being [0.0, 1.0, 0.0] and later than normal being [0.0, 0.0, 1.0].
   */
  static func arrivalTiming(_ date: Date?, withPlaceId placeId: String?, name: String) -> SetFeature? {
    // TODO: Should probably test this for edge cases that might wraparound?
    guard
      let placeId = placeId,
      let checkIn = SetSDK.instance.checkInSketch.find(byAssociation: placeId),
      let date = date
      else { return nil }
    let X = SetSDK.instance.checkInSketch.valueOf(date, inTimeZone: checkIn.timeZone)
    let cdf = checkIn.cdf(X) // Cumulative probability

    return SetFeature(name: name,
                      created: Date(),
                      header: ["arrival_timing"],
                      values: [X, cdf],
                      vector: [cdf <= 0.05 ? 1.0 : 0.0, 0.05 < cdf && cdf < 0.95 ? 1.0 : 0.0, cdf >= 0.95 ? 1.0 : 0.0],
                      version: 1,
                      association: placeId)
  }

  /**
   Different state of battery,
   - returns: [Double] 5 count long. 4 one-hot columns and a 5th double.
     first 4 bins indicate the battery states of,
     unknown, unplugged, charging, full
     the 5th bin indicates the 0.0-1.0 charge level
   */
  static func batteryState(withPlaceId placeId: String?, name: String) -> SetFeature? {
    guard let placeId = placeId else { return nil }
    let originalStatus = UIDevice.current.isBatteryMonitoringEnabled
    UIDevice.current.isBatteryMonitoringEnabled = true

    var bins: [Double] = [0.0, 0.0, 0.0, 0.0, 0.0]
    let hotBin = UIDevice.current.batteryState.rawValue
    if hotBin < bins.count {
      bins[hotBin] = 1.0
    }
    bins[4] = Double(UIDevice.current.batteryLevel)
    let values = [Double(hotBin), Double(bins[4])]

    UIDevice.current.isBatteryMonitoringEnabled = originalStatus

    return SetFeature(name: name,
                      created: Date(),
                      header: ["state", "level"],
                      values: values,
                      vector: bins,
                      version: 1,
                      association: placeId)
  }

  /**
   Probability of arriving at a given placeID within specific future time spans.
   - returns: [Double] 6 count long array of doubles.
   Array values encode the predicted probability of arriving at placeId between now and 15 mins, 1 hr, 8 hrs, 16 hrs,
   24 hrs, and longer.
   */
  static func checkInOccurrences(withPlaceId placeId: String?, fromDate date: Date, name: String) -> SetFeature? {
    let bins = [0.0, 900.0, 3600.0, 28800.0, 57600.0, 86400.0]
    guard
      let placeId = placeId,
      let encoded = SetSDK.instance.checkInSketch.encode(id: placeId, date: date, bins: bins)
      else { return nil }
    return SetFeature(name: name,
                      created: Date(),
                      header: ["date"],
                      values: encoded.0,
                      vector: encoded.1,
                      version: 1,
                      association: placeId)
  }

  /**
   Probability of departing from a given placeID within specific future time spans.
   - returns: [Double] 6 count long array of doubles.
   Array values encode the predicted probability of departing from placeId between now and 15 mins, 1 hr, 8 hrs, 16 hrs,
   24 hrs, and longer.
   */
  static func checkOutOccurrences(withPlaceId placeId: String?, fromDate date: Date, name: String) -> SetFeature? {
    let bins = [0.0, 900.0, 3600.0, 28800.0, 57600.0, 86400.0]
    guard
      let placeId = placeId,
      let encoded = SetSDK.instance.checkOutSketch.encode(id: placeId, date: date, bins: bins)
      else { return nil }
    return SetFeature(name: name,
                      created: Date(),
                      header: ["date"],
                      values: encoded.0,
                      vector: encoded.1,
                      version: 1,
                      association: placeId)
  }

  /**
   Relative frequency for 3-hour bin in the day. This feature breaks the day into 3 hour increments, and calculates
   the predicted probability of a user dwelling at the given place during each 3-hour window.
   - returns: [Double] 8 count in size, each bin is a 3 hour segment
   e.g. [0.0, 0.0, 0.0, 0.6, 0.4, 0.0, 0.0, 0.0] indicates that
   60% of occurrences happen between 9-12, 40% between 12-3
   */
  static func daytimeOccurrenceProp(withPlaceId placeId: String?, name: String) -> SetFeature? {
    guard
      let placeId = placeId,
      let daytime = SetSDK.instance.occurrencesSketch.find(byAssociation: placeId)
      else { return nil }

    let values = (0..<8).map { Double( $0 * 3) * 3600 }
    let probs = values.map { value in
      return daytime.probWindow(value, withWindow: 3.0 * 3600, isCentered: false, withWrap: false, withSpan: (0.0, 24.0 * 3600))
    }

    return SetFeature(name: name,
                      created: Date(),
                      header: ["daytime_proportion"],
                      values: values,
                      vector: probs,
                      version: 1,
                      association: placeId)
  }

  /**
   Categorical feature that encodes if a user has left earlier, as usual, or later than normal
   e.g. [1.0, 0.0, 0.0] indicates that the user departed a place earlier than normal, with normal being
   [0.0, 1.0, 0.0] and later than normal being [0.0, 0.0, 1.0].
   */
  static func departureTiming(_ date: Date?, withPlaceId placeId: String?, name: String) -> SetFeature? {
    // TODO: Should probably test this for edge cases that might wraparound?
    guard
      let placeId = placeId,
      let checkOut = SetSDK.instance.checkOutSketch.find(byAssociation: placeId),
      let date = date
      else { return nil }
    let X = SetSDK.instance.checkOutSketch.valueOf(date, inTimeZone: checkOut.timeZone)
    let cdf = checkOut.cdf(X) // Cumulative probability

    return SetFeature(name: name,
                      created: Date(),
                      header: ["departure_timing"],
                      values: [X, cdf],
                      vector: [cdf <= 0.05 ? 1.0 : 0.0, 0.05 < cdf && cdf < 0.95 ? 1.0 : 0.0, cdf >= 0.95 ? 1.0 : 0.0],
                      version: 1,
                      association: placeId)
  }

  /**
   Encodes the predicted remaining duration at a given id based on the current observed duration.
   - returns: [Double] 5 count in size with predicted probabilities of dwelling at a given id for an additional
   15 min, 1 hr, 8 hrs, 16 hrs, and longer.
   */
  static func dwellDuration(_ duration: TimeInterval?, withPlaceId placeId: String?, name: String) -> SetFeature? {
    let bins = [0.0, 900.0, 3600.0, 28800.0, 57600.0]
    guard
      let placeId = placeId,
      let duration = duration,
      let encoded = SetSDK.instance.dwellTimesSketch.encode(id: placeId, duration: duration, bins: bins)
      else { return nil }
    return SetFeature(name: name,
                      created: Date(),
                      header: bins.map { String($0) },
                      values: encoded.0,
                      vector: encoded.1,
                      version: 1,
                      association: placeId)
  }

  /**
   Encodes the start time of user dwelling at a given place.
   - returns: [Double] 38 count in size with the first 12 values encode the month (where Jan is 0), the next 7 encode
   the weekday (where Sun is 0), the next 12 encode the clock-face hour, with midnight and noon being 0, the next two
   encode AM/PM (with AM being 0), and the final 6 encode 10-minute intervals of the hour.
   e.g. [0.0, 1.0, 0.0, 0.0, 0.0, 0.0] indicates 20 mins past the hour.
   - returns: [Double] ...
   */
  static func dwellEnd(_ end: Date?, withPlaceId placeId: String?, name: String) -> SetFeature? {
    guard let placeId = placeId, let end = end else { return nil }
    return BasicFeatureGenerator.feature(fromDate: end, name: name, association: placeId)
  }

  /**
   Encodes the start time of user dwelling at a given place.
   - returns: [Double] 38 count in size with the first 12 values encode the month (where Jan is 0), the next 7 encode
   the weekday (where Sun is 0), the next 12 encode the clock-face hour, with midnight and noon being 0, the next two
   encode AM/PM (with AM being 0), and the final 6 encode 10-minute intervals of the hour.
   e.g. [0.0, 1.0, 0.0, 0.0, 0.0, 0.0] indicates 20 mins past the hour.
   */
  static func dwellStart(_ start: Date?, withPlaceId placeId: String?, name: String) -> SetFeature? {
    guard let placeId = placeId, let start = start else { return nil }
    return BasicFeatureGenerator.feature(fromDate: start, name: name, association: placeId)
  }

  /**
   Encodes the proportion of time a user spends at a given place between 11 am and 3 pm.
   - returns: [Double] 1 count in size
   e.g. [0.5] indicates that the user spends about 50% of their time at a given location in the middle of the day.
   */
  static func elevenToThreeProportion(withPlaceId placeId: String?, name: String) -> SetFeature? {
    guard
      let placeId = placeId,
      let hist = SetSDK.instance.occurrencesSketch.find(byAssociation: placeId)
      else { return nil }
    let proportion = hist.probWindow(3600 * 11.0, withWindow: 3600 * 4.0,
                                     isCentered: false, withWrap: false)
    return BasicFeatureGenerator.feature(fromDoubles: [proportion],
                                         name: name,
                                         header: ["eleven_to_three"],
                                         association: placeId)
  }

  /**
   Categorical feature that encodes if user is at a place longer than their normal dwell times.
   - returns: [Double] 1 count in size
   e.g. [1.0] indicates that the user is currently dwelling at a place longer than 95% of previous dwell times
   */
  static func isDwellingLonger(_ duration: TimeInterval?, withPlaceId placeId: String?, name: String) -> SetFeature? {
    guard let durationsSketch = SetSDK.instance.durationsSketch else {
      return nil
    }
    guard let placeId = placeId, let durations = durationsSketch.find(byAssociation: placeId) else {
      return nil
    }
    // TODO: Test to see if using cdf is more appropriate?
    let quant = durations.quantiles(0.95) ?? 0.0
    let duration = duration ?? 0.0

    return SetFeature(name: name,
                      created: Date(),
                      header: ["is_dwellling_longer"],
                      values: [duration],
                      vector: [duration > quant ? 1.0 : 0.0],
                      version: 1,
                      association: placeId)
  }

  /**
   Returns single 1-hot encoding if it is the weekend or not.
   - returns: [Double] 1 count in size
   e.g. [1.0] indicates that current date is Sat or Sun
   */
  static func isWeekend(fromDate date: Date, name: String) -> SetFeature? {
    guard
      let calendar = NSCalendar(calendarIdentifier: NSCalendar.Identifier.gregorian),
      let weekday = calendar.components([.weekday], from: date).weekday
      else { return nil }
    var value = 0.0
    if weekday == 1 || weekday == 7 {
      value = 1.0
    }
    return SetFeature(name: name,
                      created: Date(),
                      header: ["isWeekend"],
                      values: [Double(weekday)],
                      vector: [value],
                      version: 1)
  }

  /**
   Returns the median dwell time for a given id, as well as the fraction of the day that this dwell time encompasses.
   This is used primarily as an input to other SetFeatures.
   - returns: [Double] of 2 count, with the first component storing the median known dwell time / 24hr period, and
   the second component stores the current dwell time divided by the median known dwell time.
   */
  static func medianDwellTime(withDuration duration: TimeInterval?, withPlaceId placeId: String?, name: String) -> SetFeature? {
    guard
      let placeId = placeId,
      let duration = duration,
      let median = SetSDK.instance.dwellTimesSketch.median(id: placeId),
      let rawMedian = median.0.first,
      let rawMedianProp = median.1.first
      else { return nil }
    let fraction = duration / rawMedian
    let scaled = fraction > 1.0 ? 1.0 : fraction
    return SetFeature(name: name,
                      created: Date(),
                      header: ["median", "fraction_of_median"],
                      values: [rawMedian, rawMedianProp, duration],
                      vector: [rawMedianProp, scaled],
                      version: 2,
                      association: placeId)
  }

  /**
   Returns the proportion of the overall time spent at location id between 9 and 5. This is useful for calculating
   things like 'workplaces', daytime activities, etc. This is used primarily as an input to other SetFeatures.
   - returns: [Double] of 1 count, which contains the cumulative probability of dwelling at location id between 9 and 5.
   */
  static func nineToFiveProportion(withPlaceId placeId: String?, name: String) -> SetFeature? {
    guard
      let placeId = placeId,
      let hist = SetSDK.instance.occurrencesSketch.find(byAssociation: placeId)
      else { return nil }
    let proportion = hist.probWindow(3600 * 9.0, withWindow: 3600 * 8.0,
                                     isCentered: false, withWrap: false)
    return BasicFeatureGenerator.feature(fromDoubles: [proportion],
                                         name: name,
                                         header: ["nine_to_five"],
                                         association: placeId)
  }

  /**
   Returns 1-hot for each 4 parts of day
   - returns: [Double] 1-hot encoding for each 4 parts of day: Morning, Afternoon, Evening, Night
   e.g. [1.0, 0.0, 0.0, 0.0] indicates that current datetime is Morning﻿
   */
  static func partOfDay(fromDate date: Date, name: String) -> SetFeature? {
    guard
      let calendar = NSCalendar(calendarIdentifier: NSCalendar.Identifier.gregorian),
      let hour = calendar.components([.hour], from: date).hour
      else { return nil }
    // Morning, Afternoon, Evening, Night
    var oneHot = [0.0, 0.0, 0.0, 0.0]
    if hour < 5 || 21 <= hour {
      oneHot[3] = 1.0 // Night
    } else if hour < 12 {
      oneHot[0] = 1.0 // Morning
    } else if hour < 17 {
      oneHot[1] = 1.0 // Afternoon
    } else {
      oneHot[2] = 1.0 // Evening
    }
    return SetFeature(name: name,
                      created: Date(),
                      header: ["morning, afternoon, evening, night"],
                      values: [Double(hour)],
                      vector: oneHot,
                      version: 1)
  }

  /**
   Rank of inbound transitions relative to all other places. This is one of Set's 'magic' features, that is
   more useful as part of other features than as a feature on its own.
   - returns: [Double] of 1 count representing the rank inbound transition percentile for a given place.
   */
  static func placeRankInboundTransitionsPercentile(withPlaceId placeId: String?, name: String) -> SetFeature? {
    guard
      let placeId = placeId,
      let rankInboundPercentile = SetSDK.instance.transitionsSketch.rankInboundPercentile(forPlaceId: placeId)
      else { return nil }
    return BasicFeatureGenerator.feature(fromDoubles: [rankInboundPercentile],
                                         name: name,
                                         header: ["percentile"],
                                         association: placeId)
  }

  /**
   The rank total duration percentile for a given id. This is useful for getting a sense of which duration
   histogram represents the most time spent at a given location/id.
   - returns: [Double] of 1 count, with the rank of total dwell time at a given place relative to all other places
   */
  static func rankTotalDurationPercentile(withPlaceId placeId: String?, name: String) -> SetFeature? {
    guard
      let placeId = placeId,
      let rankTotalDurationPercentile = SetSDK.instance.dwellTimesSketch.rankTotalDurationPercentile(forId: placeId)
      else { return nil }
    return BasicFeatureGenerator.feature(fromDoubles: [rankTotalDurationPercentile],
                                         name: name,
                                         header: ["rank_duration_percentile"],
                                         association: placeId)
  }

  /**
   Rank of outbound transitions relative to all other places. This is one of Set's 'magic' features, that is
   more useful as part of other features than as a feature on its own.
   - returns: [Double] of 1 count representing the rank outbound transition percentile for a given place.
   */
  static func placeRankOutboundTransitionsPercentile(withPlaceId placeId: String?, name: String) -> SetFeature? {
    guard
      let placeId = placeId,
      let rankOutboundPercentile = SetSDK.instance.transitionsSketch.rankOutboundPercentile(forPlaceId: placeId)
      else { return nil }
    return BasicFeatureGenerator.feature(fromDoubles: [rankOutboundPercentile],
                                         name: name,
                                         header: ["percentile"],
                                         association: placeId)
  }

  /**
  Categorical feature that encodes if user is at a place outside their normal times
  - returns: [Double] 3 count in size
  e.g. [1.0, 0.0, 0.0] indicates that the user is currently dwelling at a place earlier than normal, with normal being
  [0.0, 1.0, 0.0] and later than normal being [0.0, 0.0, 1.0].
   */
  static func placeTimeNormality(fromDate date: Date, withPlaceId placeId: String?, name: String) -> SetFeature? {
    // TODO: Should probably test this for edge cases that might wraparound?
    guard let occurrencesSketch = SetSDK.instance.occurrencesSketch else { return nil }
    guard let placeId = placeId, let occurrences = occurrencesSketch.find(byAssociation: placeId) else { return nil }
    let X = occurrencesSketch.valueOf(date, inTimeZone: occurrences.timeZone)
    let cdf = occurrences.cdf(X) // Cumulative probability
    return SetFeature(name: name,
                      created: Date(),
                      header: ["place_time_normality"],
                      values: [X, cdf],
                      vector: [cdf <= 0.05 ? 1.0 : 0.0, 0.05 < cdf && cdf < 0.95 ? 1.0 : 0.0, cdf >= 0.95 ? 1.0 : 0.0],
                      version: 1,
                      association: placeId)
  }

  /**
   Whether or not the user is in a 'reachable' state (i.e., has wifi or cell connnectivity)
   - returns [Double] 2 count in size. Two 'flags', one for wifi and one for cell (wwan). In both cases, 0 indicates
   no connectivity and 1 indicates connectivity. e.g., [0, 1] indicates that the user has cell connectivity but not
   wifi.
   - returns wifi: 0 if no wifi, 1 if wifi connection
   - returns cell: 0 if no cell, 1 if cell connection
   */
  static func reachabilityState(withPlaceId placeId: String?, name: String) -> SetFeature? {
    guard
      let reachabilityService = try? DefaultReachabilityService()
      else { return nil }
    let oneHot: [Double] = [
      reachabilityService._reachability.isReachableViaWiFi ? 1 : 0,
      reachabilityService._reachability.isReachableViaWWAN ? 1 : 0
    ]
    return BasicFeatureGenerator.feature(fromDoubles: oneHot,
                                         name: name,
                                         header: ["wifi", "wwan"],
                                         association: placeId)

  }

  /**
   Relative frequency of occurrences at a given place for each day of the week.
   - returns: [Double] 7 count in size, each bin is a single day of week, sunday first
   e.g. [0.0, 0.0, 0.3, 0.6, 0.1, 0.0, 0.0] indicates that
   30% of visits happen on Tue, 60% on Wed, 10% on Thur
   */
  static func weekdayOccurrenceProp(withPlaceId placeId: String?, name: String) -> SetFeature? {
    guard
      let placeId = placeId,
      let weekdays = SetSDK.instance.weekDaySketch.find(byAssociation: placeId)
      else { return nil }
    var counts = [0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0]
    for bin in weekdays.bins where bin.center <= 7.0 {
      counts[Int(bin.center) - 1] += Double(bin.count)
    }
    let total = Double(counts.reduce(0) { $0 + $1 })
    let props = counts.map { $0 / total }
    return SetFeature(name: name,
                      created: Date(),
                      header: ["weekday_proportion"],
                      values: counts,
                      vector: props,
                      version: 1,
                      association: placeId)
  }
}
