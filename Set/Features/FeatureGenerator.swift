import Foundation
import UIKit

internal struct FeatureGenerator {

  static func activityState(name: String, currentHotBinIndex current: Int?) -> SetFeature? {
    let currentActivity = SetSDK.instance.location.value?.activityType
    guard let activity = currentActivity else { return nil }
    let changed = activity.hotBinIndex != current
    let vector = activity.encode()

    return SetFeature(name: name,
                      created: Date(),
                      header: ["stationary", "walking", "running", "auto", "cycling"],
                      values: vector,
                      vector: vector,
                      version: 1,
                      changed: changed)
  }

  static func arrival(name: String, currentFeature current: SetFeature?) -> SetFeature? {
    let currentArrival = SetSDK.instance.checkOutIn.arrival.value
    guard let arrival = currentArrival else { return nil }
    let changed = !(arrival.id == current?.association && arrival.start.timeIntervalSince1970 == current?.values[0])
    return BasicFeatureGenerator.feature(fromDate: arrival.start, name: name, association: arrival.id, changed: changed)
  }

  // Returns 4 one-hot columns and a 5th double
  // .unknown, .unplugged, .charging, .full, raw percent-full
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

  static func departure(name: String, currentFeature current: SetFeature?) -> SetFeature? {
    let currentDeparture = SetSDK.instance.checkOutIn.departure.value
    guard let departure = currentDeparture else { return nil }
    let changed = !(departure.id == current?.association && departure.end.timeIntervalSince1970 == current?.values[0])
    return BasicFeatureGenerator.feature(fromDate: departure.end, name: name, association: departure.id, changed: changed)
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
                                         header: ["eleven_to_three"],
                                         association: placeId)
  }

  // Returns the fraction, Median Dwell / 24h
  static func medianDwellTime(withPlaceId placeId: String?, name: String) -> SetFeature? {
    guard
      let placeId = placeId,
      let median = SetSDK.instance.dwellTimesSketch.median(id: placeId)
      else { return nil }
    return SetFeature(name: name,
                         created: Date(),
                         header: ["median"],
                         values: median.0,
                         vector: median.1,
                         version: 1,
                         association: placeId)
  }

  static func movingState(name: String, currentFeature current: SetFeature?) -> SetFeature? {
    let currentActivity = SetSDK.instance.location.value?.activityType
    guard let activity = currentActivity else { return nil }
    let value = activity.rawValue == 0 ? 0 : 1
    let changed = value != current?.intVector[0]
    let vector = [Double(value)]

    return SetFeature(name: name,
                      created: Date(),
                      header: ["moving"],
                      values: vector,
                      vector: vector,
                      version: 1,
                      changed: changed)
  }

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

  static func placeRankMassPercentile(withPlaceId placeId: String?, name: String) -> SetFeature? {
    guard
      let placeId = placeId,
      let rankMassPercentile = SetSDK.instance.placesSketch.rankMassPercentile(forId: placeId)
      else { return nil }
    return BasicFeatureGenerator.feature(fromDoubles: [rankMassPercentile],
                                         name: name,
                                         header: ["percentile"],
                                         association: placeId)
  }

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

  static func pluggedInState(name: String, batteryState: SetFeature?, currentFeature current: SetFeature?) -> SetFeature? {
    guard let battery = batteryState else { return nil }
    let value = battery.intVector[2] == 1 || battery.intVector[3] == 1 ? 1 : 0
    let changed = value != current?.intVector[0]
    let vector = [Double(value)]

    return SetFeature(name: name,
                      created: Date(),
                      header: ["pluggedIn"],
                      values: vector,
                      vector: vector,
                      version: 1,
                      changed: changed)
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

  // Returns the relative frequency for each day-bin
  // e.g. [0.0, 0.0, 0.3, 0.6, 0.1, 0.0, 0.0] indicates that
  // 30% of visits happen on Tue, 60% on Wed, 10% on Thur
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

  static func wifiState(withPlaceId placeId: String?, name: String, reachabilityService: DefaultReachabilityService?, currentFeature current: SetFeature?) -> SetFeature? {
    guard
      let placeId = placeId,
      let reachabilityService = reachabilityService
      else { return nil }

    let state: Int = reachabilityService._reachability.isReachableViaWiFi ? 1 : 0
    let changed = state != current?.intVector[0]

    return BasicFeatureGenerator.feature(fromDoubles: [Double(state)],
                                         name: name,
                                         version: 2,
                                         header: ["wifi", "wwan"],
                                         association: placeId,
                                         changed: changed)
  }

  static func wwanState(name: String, reachabilityService: DefaultReachabilityService?, currentFeature current: SetFeature?) -> SetFeature? {
    guard
      let reachabilityService = reachabilityService
      else { return nil }

    let state: Int = reachabilityService._reachability.isReachableViaWWAN ? 1 : 0
    let changed = state != current?.intVector[0]

    return BasicFeatureGenerator.feature(fromDoubles: [Double(state)],
                                         name: name,
                                         version: 1,
                                         header: ["wwan"],
                                         changed: changed)
  }

  static func connectivityState(name: String, wifiState: SetFeature?, wwanState: SetFeature?, currentFeature current: SetFeature?) -> SetFeature? {
    let state = wifiState?.intVector[0] == 1 || wwanState?.intVector[0] == 1 ? 1 : 0
    let changed = state != current?.intVector[0]

    return BasicFeatureGenerator.feature(fromDoubles: [Double(state)],
                                         name: name,
                                         version: 1,
                                         header: ["connectivity"],
                                         changed: changed)
  }

}
