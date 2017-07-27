import Foundation
import UIKit

internal struct FeatureGenerator {

  /**
   SetFeature generator: different state of battery,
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
 Returns the fraction,
 - parameter withTransitionState: current arrival state containing current duration
 - parameter withPlaceId: current checked in place
 - returns: SetFeature containing 1. Median Known Dwell / 24h and 2. Current Dwell / Median Known Dwell
 */
  static func medianDwellTime(withTransitionState transitionState: SetTransitionState?, withPlaceId placeId: String?, name: String) -> SetFeature? {
    guard
      let placeId = placeId,
      let transitionState = transitionState,
      let median = SetSDK.instance.dwellTimesSketch.median(id: placeId),
      let rawMedian = median.0.first,
      let rawMedianProp = median.1.first
      else { return nil }
    let fraction = transitionState.duration / rawMedian
    let scaled = fraction > 1.0 ? 1.0 : fraction
    return SetFeature(name: name,
                         created: Date(),
                         header: ["median", "fraction_of_median"],
                         values: [rawMedian, rawMedianProp, transitionState.duration],
                         vector: [rawMedianProp, scaled],
                         version: 2,
                         association: placeId)
  }

  /**
   SetFeature Generator
   - returns rankInboundPercentile: rank of inbound transtions relative to all other places
   */
  static func placeRankInboundTransitionsPercentile(withPlaceId placeId: String?, name: String) -> SetFeature? {
    guard
      let placeId = placeId,
      let rankInboundPercentile = SetSDK.instance.transitionsSketch.rankInboundPercentile(forPlaceId: placeId)
      else { return nil }
    return BasicFeatureGenerator.feature(fromDoubles: [rankInboundPercentile],
                                         name: name,
                                         association: placeId,
                                         header: ["percentile"])
  }

  static func placeRankMassPercentile(withPlaceId placeId: String?, name: String) -> SetFeature? {
    guard
      let placeId = placeId,
      let rankMassPercentile = SetSDK.instance.placesSketch.rankMassPercentile(forId: placeId)
      else { return nil }
    return BasicFeatureGenerator.feature(fromDoubles: [rankMassPercentile],
                                         name: name,
                                         association: placeId,
                                         header: ["percentile"])
  }

  static func placeRankOutboundTransitionsPercentile(withPlaceId placeId: String?, name: String) -> SetFeature? {
    guard
      let placeId = placeId,
      let rankOutboundPercentile = SetSDK.instance.transitionsSketch.rankOutboundPercentile(forPlaceId: placeId)
      else { return nil }
    return BasicFeatureGenerator.feature(fromDoubles: [rankOutboundPercentile],
                                         name: name,
                                         association: placeId,
                                         header: ["percentile"])
  }


  /**
   SetFeature Generator
   - returns wifi: 0 if no wifi, 1 if wifi connection
   - returns cell: 0 if no cell, 1 if cell connection
   */
  static func reachabilityState(withPlaceId placeId: String?, name: String) -> SetFeature? {
    guard
      let placeId = placeId,
      let reachabilityService = try? DefaultReachabilityService()
      else { return nil }

    let oneHot: [Double] = [
      reachabilityService._reachability.isReachableViaWiFi ? 1 : 0,
      reachabilityService._reachability.isReachableViaWWAN ? 1 : 0
    ]

    return BasicFeatureGenerator.feature(fromDoubles: oneHot,
                                         name: name,
                                         association: placeId,
                                         header: ["wifi", "wwan"])

  }

  static func transitionStateDuration(withTransitionState transitionState: SetTransitionState?, withPlaceId placeId: String?, name: String) -> SetFeature? {
    let bins = [0.0, 900.0, 3600.0, 28800.0, 57600.0]
    guard
      let placeId = placeId,
      let transitionState = transitionState,
      let encoded = SetSDK.instance.dwellTimesSketch.encode(id: placeId, duration: transitionState.duration, bins: bins)
      else { return nil }
    return SetFeature(name: name,
                      created: Date(),
                      header: bins.map { String($0) },
                      values: encoded.0,
                      vector: encoded.1,
                      version: 1,
                      association: placeId)
  }

  static func transitionStateEnd(withTransitionState transitionState: SetTransitionState?, withPlaceId placeId: String?, name: String) -> SetFeature? {
    guard
      let placeId = placeId,
      let transitionState = transitionState
      else { return nil }
    return BasicFeatureGenerator.feature(fromDate: transitionState.end,
                                         name: name,
                                         association: placeId)
  }

  static func transitionStateKnown(withTransitionState transitionState: SetTransitionState?, withPlaceId placeId: String?, name: String) -> SetFeature? {
    guard let placeId = placeId,
          let transitionState = transitionState
      else { return nil }
    return BasicFeatureGenerator.feature(fromBool: transitionState.type == .known,
                                         name: name,
                                         association: placeId)
  }

  static func transitionStateStart(withTransitionState transitionState: SetTransitionState?, withPlaceId placeId: String?, name: String) -> SetFeature? {
    guard let placeId = placeId,
          let transitionState = transitionState
      else { return nil }
    return BasicFeatureGenerator.feature(fromDate: transitionState.end,
                                         name: name,
                                         association: placeId)
  }

  /**
   SetFeature Generator: relative frequency for 3-hour bin in the day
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
   SetFeature Generator: relative frequency for each day-bin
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

  static var lastArrival: SetTransitionState?

  static func arrival(name: String) -> SetFeature? {
    let currentArrival = SetSDK.instance.checkOutIn.arrival.value
    defer {
      lastArrival = currentArrival
    }
    guard let arrival = currentArrival, lastArrival == nil else { return nil }
    return BasicFeatureGenerator.feature(fromDate: arrival.start, name: name, association: arrival.id)
  }

  static var lastDeparture: SetTransitionState?

  static func departure(name: String) -> SetFeature? {
    let currentDeparture = SetSDK.instance.checkOutIn.departure.value
    defer {
      lastDeparture = currentDeparture
    }
    guard let departure = currentDeparture, departure.id != lastDeparture?.id || departure.end != lastDeparture?.end else { return nil }
    return BasicFeatureGenerator.feature(fromDate: departure.end, name: name, association: departure.id)
  }

  /* Begin Work features */

  static func nineToFiveProportion(withPlaceId placeId: String?, name: String) -> SetFeature? {
    guard
      let placeId = placeId,
      let hist = SetSDK.instance.occurrencesSketch.find(byAssociation: placeId)
      else { return nil }

    let proportion = hist.probWindow(3600 * 9.0, withWindow: 3600 * 8.0,
                                     isCentered: false, withWrap: false)
    return BasicFeatureGenerator.feature(fromDoubles: [proportion],
                                         name: name,
                                         association: placeId,
                                         header: ["nine_to_five"])
  }

  static func elevenToThreeProportion(withPlaceId placeId: String?, name: String) -> SetFeature? {
    guard
      let placeId = placeId,
      let hist = SetSDK.instance.occurrencesSketch.find(byAssociation: placeId)
      else { return nil }

    let proportion = hist.probWindow(3600 * 11.0, withWindow: 3600 * 4.0,
                                     isCentered: false, withWrap: false)
    return BasicFeatureGenerator.feature(fromDoubles: [proportion],
                                         name: name,
                                         association: placeId,
                                         header: ["eleven_to_three"])
  }
}
