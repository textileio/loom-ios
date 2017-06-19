import Foundation
import UIKit

internal struct FeatureGenerator {

  static func batteryState(withPlaceId placeId: String?, name: String) -> SetFeature? {
    guard let placeId = placeId else { return nil }
    /*
     returns 4 one-hot columns and a 5th float
     - .unknown
     - .unplugged
     - .charging
     - .full
     - raw percent-full
     */
    let originalStatus = UIDevice.current.isBatteryMonitoringEnabled
    UIDevice.current.isBatteryMonitoringEnabled = true
    var bins: [Float] = [0.0, 0.0, 0.0, 0.0, 0.0]
    let hotBin = UIDevice.current.batteryState.rawValue
    if hotBin < bins.count { bins[hotBin] = 1.0 }
    bins[4] = UIDevice.current.batteryLevel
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
    let set = SetSDK.instance
    let bins = [0.0, 900.0, 3600.0, 28800.0, 57600.0, 86400.0]
    guard let placeId = placeId, let encoded = set.checkInSketch.encode(id: placeId, date: date, bins: bins) else { return nil }
    return SetFeature(name: name,
                         created: Date(),
                         header: ["date"],
                         values: encoded.0,
                         vector: encoded.1.map {
                          Float($0)
      },
                         version: 1,
                         association: placeId)
  }

  static func checkOutOccurrences(withPlaceId placeId: String?, fromDate date: Date, name: String) -> SetFeature? {
    let set = SetSDK.instance
    let bins = [0.0, 900.0, 3600.0, 28800.0, 57600.0, 86400.0]
    guard let placeId = placeId, let encoded = set.checkOutSketch.encode(id: placeId, date: date, bins: bins) else { return nil }
    return SetFeature(name: name,
                      created: Date(),
                      header: ["date"],
                      values: encoded.0,
                      vector: encoded.1.map {
                        Float($0)
      },
                      version: 1,
                      association: placeId)
  }

  static func medianDwellTime(withPlaceId placeId: String?, name: String) -> SetFeature? {
    let set = SetSDK.instance
    /*
     given a placeId
     returns the fraction, Median Dwell / 24h
     */
    guard let placeId = placeId, let median = set.dwellTimesSketch.median(id: placeId) else { return nil }
    let medianTime = median.0
    let medianTimeProp = median.1.map{ Float($0) }
    return SetFeature(name: name,
                         created: Date(),
                         header: ["median"],
                         values: medianTime,
                         vector: medianTimeProp,
                         version: 1,
                         association: placeId)
  }

  static func placeRankInboundTransitionsPercentile(withPlaceId placeId: String?, name: String) -> SetFeature? {
    let set = SetSDK.instance
    guard let placeId = placeId, let rankInboundPercentile = set.transitionsSketch.rankInboundPercentile(forPlaceId: placeId) else { return nil }
    return BasicFeatureGenerator.feature(fromDoubles: [rankInboundPercentile], name: name, association: placeId, header: ["percentile"])
  }

  static func placeRankOutboundTransitionsPercentile(withPlaceId placeId: String?, name: String) -> SetFeature? {
    let set = SetSDK.instance
    guard let placeId = placeId, let rankOutboundPercentile = set.transitionsSketch.rankOutboundPercentile(forPlaceId: placeId) else { return nil }
    return BasicFeatureGenerator.feature(fromDoubles: [rankOutboundPercentile], name: name, association: placeId, header: ["percentile"])
  }

  static func placeRankMassPercentile(withPlaceId placeId: String?, name: String) -> SetFeature? {
    let set = SetSDK.instance
    guard let placeId = placeId, let rankMassPercentile = set.placesSketch.rankMassPercentile(forId: placeId) else { return nil }
    return BasicFeatureGenerator.feature(fromDoubles: [rankMassPercentile], name: name, association: placeId, header: ["percentile"])
  }

  static func reachabilityState(withPlaceId placeId: String?, name: String) -> SetFeature? {
    guard let placeId = placeId else { return nil }
    /*
     returns 2 one-hot columns
     - wifi 0/1
     - cell 0/1
     */

    let reachabilityService = try! DefaultReachabilityService()
    let oneHot: [Double] = [
      reachabilityService._reachability.isReachableViaWiFi ? 1 : 0,
      reachabilityService._reachability.isReachableViaWWAN ? 1 : 0]
    return BasicFeatureGenerator.feature(fromDoubles: oneHot, name: name, association: placeId, header: ["wifi", "wwan"])

  }

  static func transitionStateEnd(withTransitionState transitionState: SetTransitionState?, withPlaceId placeId: String?, name: String) -> SetFeature? {
    guard let placeId = placeId, let transitionState = transitionState else { return nil }
    return BasicFeatureGenerator.feature(fromDate: transitionState.end, name: name, association: placeId)
  }

  static func transitionStateDuration(withTransitionState transitionState: SetTransitionState?, withPlaceId placeId: String?, name: String) -> SetFeature? {
    let set = SetSDK.instance
    let bins = [0.0, 900.0, 3600.0, 28800.0, 57600.0]
    guard let placeId = placeId, let transitionState = transitionState,
      let encoded = set.dwellTimesSketch.encode(id: placeId, duration: transitionState.duration, bins: bins)
      else { return nil }
    return SetFeature(name: name,
                         created: Date(),
                         header: bins.map { String($0) },
                         values: encoded.0,
                         vector: encoded.1.map { Float($0) },
                         version: 1,
                         association: placeId)
  }

  static func transitionStateKnown(withTransitionState transitionState: SetTransitionState?, withPlaceId placeId: String?, name: String) -> SetFeature? {
    guard let placeId = placeId, let transitionState = transitionState else { return nil }
    return BasicFeatureGenerator.feature(fromBool: transitionState.type == .known, name: name, association: placeId)
  }

  static func transitionStateStart(withTransitionState transitionState: SetTransitionState?, withPlaceId placeId: String?, name: String) -> SetFeature? {
    guard let placeId = placeId, let transitionState = transitionState else { return nil }
    return BasicFeatureGenerator.feature(fromDate: transitionState.end, name: name, association: placeId)
  }

  static func weekdayOccurrenceProp(withPlaceId placeId: String?, name: String) -> SetFeature? {
    let set = SetSDK.instance
    /*
     given a placeId
     returns the relative frequency for each day-bin
     e.g. [0.0, 0.0, 0.3, 0.6, 0.1, 0.0, 0.0] indicates
     that 30% of visits happen on Tue, 60% on Wed, 10% on Thur
     */
    guard let placeId = placeId, let weekdays = set.weekDaySketch.find(byAssociation: placeId) else { return nil }
    var counts = [0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0]
    weekdays.bins.forEach({ bin in
      if bin.center <= 7.0 {
        counts[Int(bin.center) - 1] += Double(bin.count)
      }
    })
    let total = Float(counts.reduce(0) { $0 + $1})
    let props = counts.map { Float($0) / total }
    return SetFeature(name: name,
                         created: Date(),
                         header: ["weekday_proportion"],
                         values: counts,
                         vector: props,
                         version: 1,
                         association: placeId)
  }

  static func arrival(name: String) -> SetFeature? {
    guard let arrival = SetSDK.instance.checkOutIn.arrival.value
      else { return nil }

    return SetFeature(name: name,
                      created: Date(),
                      header: ["some_arrival"],
                      values: [Double](),
                      vector: FeatureVector(),
                      version: 1,
                      association: arrival.id)
  }

  static func departure(name: String) -> SetFeature? {
    guard let departure = SetSDK.instance.checkOutIn.departure.value
      else { return nil }

    return SetFeature(name: name,
                      created: Date(),
                      header: ["some_departure"],
                      values: [Double](),
                      vector: FeatureVector(),
                      version: 1,
                      association: departure.id)
  }
}
