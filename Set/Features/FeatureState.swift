import Foundation
import RxSwift
import UIKit

internal enum FeatureType: String {
  case batteryState = "battery_state"
  case medianDwellTime = "median_dwell_time"
  case weekdayOccurrenceProp = "weekday_occurrence_proportion"
  case currentTime = "current_time"
  case transitionStateStart = "transition_state_start"
  case transitionStateEnd = "transition_state_end"
  case transitionStateDuration = "transition_state_duration"
  case transitionStateKnown = "transition_state_known"
  case checkInOccurrences = "check_in_occurrences"
  case checkOutOccurrences = "check_out_occurrences"
  case placeRankMassPercentile = "place_rank_mass_percentile"
  case placeRankOutboundTransitionsPercentile = "place_rank_outbound_transitions_percentile"
  case placeRankInboundTransitionsPercentile = "place_rank_inbound_transitions_percentile"

  // Features will be evaluated in this order
  static let all = [
    batteryState,
    medianDwellTime,
    weekdayOccurrenceProp,
    currentTime,
    transitionStateStart,
    transitionStateEnd,
    transitionStateDuration,
    transitionStateKnown,
    checkInOccurrences,
    checkOutOccurrences,
    placeRankMassPercentile,
    placeRankOutboundTransitionsPercentile,
    placeRankInboundTransitionsPercentile
  ]

  var vectorLength: Int {
    switch self {
    case .batteryState:
      return 5
    case .medianDwellTime:
      return 1
    case .weekdayOccurrenceProp:
      return 7
    case .currentTime:
      return 38
    case .transitionStateStart:
      return 38
    case .transitionStateEnd:
      return 38
    case .transitionStateDuration:
      return 5
    case .transitionStateKnown:
      return 1
    case .checkInOccurrences:
      return 5
    case .checkOutOccurrences:
      return 5
    case .placeRankMassPercentile:
      return 1
    case .placeRankOutboundTransitionsPercentile:
      return 1
    case .placeRankInboundTransitionsPercentile:
      return 1
    }
  }
}

internal final class FeatureState {

  static func vectorLength(types: [FeatureType]) -> Int {
    var length = 0
    for type in types {
      length += type.vectorLength
    }
    return length
  }

  private var state: [String: SetFeature?] = [:]

  lazy private var updated: Observable<Date> = self.latestUpdate
      .asObservable()
      .filter { $0 != nil }
      .map { $0! }
      .share()

  let latestUpdate: Variable<Date?> = Variable(nil)

  private var nets: [SetNet] = []
  private var disposeBag = DisposeBag()

  init() {
    for type in FeatureType.all {
      state[type.rawValue] = nil
    }
  }

  func register(net: SetNet) {
    nets.append(net)

    guard state[net.config.name] == nil else {
      fatalError("A net with that name already exits")
    }
    state[net.config.name] = nil
  }

  func onNext(handler: @escaping ([String: SetFeature?]) -> Void) {
    updated.subscribe(onNext: { _ in
      handler(self.state)
    })
    .addDisposableTo(disposeBag)
  }

  func next() {
    // Generate all core types
    let result = generate(coreTypes: FeatureType.all)

    // Update stored state
    state = result.state

    // Update updated
    latestUpdate.value = result.updated

    // Feed registered nets with new features
    feed()
  }

  func generate(coreTypes: [FeatureType], placeId: String? = nil) -> (state: [String: SetFeature?], updated: Date) {
    let updated = Date()
    var state: [String: SetFeature?] = [:]
    let set = SetSDK.instance

    let lastArrivalTransitionState = set.checkOutIn.getLastArrival()
    let lastArrivalPlaceId = placeId ?? lastArrivalTransitionState?.id

    // Update the core state features
    for coreType in FeatureType.all {
      var feature: SetFeature?
      switch coreType {

      case .batteryState:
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
        feature = SetFeature(name: coreType.rawValue,
                             created: Date(),
                             header: ["state", "level"],
                             values: values,
                             vector: bins,
                             version: 1,
                             association: lastArrivalPlaceId)
        UIDevice.current.isBatteryMonitoringEnabled = originalStatus

      case .medianDwellTime:
        /*
         given a placeId
         returns the fraction, Median Dwell / 24h
         */
        if let placeId = lastArrivalPlaceId {
          var medianTime = [0.0]
          var medianTimeProp: [Float] = [0.0]
          if let median = set.dwellTimesSketch.median(id: placeId) {
            medianTime = median.0
            medianTimeProp = median.1.map{ Float($0) }
          }
          feature = SetFeature(name: coreType.rawValue,
                               created: Date(),
                               header: ["median"],
                               values: medianTime,
                               vector: medianTimeProp,
                               version: 1,
                               association: placeId)
        }

      case .weekdayOccurrenceProp:
        /*
         given a placeId
         returns the relative frequency for each day-bin 
         e.g. [0.0, 0.0, 0.3, 0.6, 0.1, 0.0, 0.0] indicates
         that 30% of visits happen on Tue, 60% on Wed, 10% on Thur
         */
        if let placeId = lastArrivalPlaceId, let weekdays = set.weekDaySketch.find(byAssociation: placeId) {
          var counts = [0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0]
          weekdays.bins.forEach({ bin in
            if bin.center <= 7.0 {
              counts[Int(bin.center) - 1] += Double(bin.count)
            }
          })
          let total = Float(counts.reduce(0) { $0 + $1})
          let props = counts.map { Float($0) / total }
          feature = SetFeature(name: coreType.rawValue,
                               created: Date(),
                               header: ["weekday_proportion"],
                               values: counts,
                               vector: props,
                               version: 1,
                               association: placeId)
        }

      case .currentTime:
        feature = BasicFeatureGenerator.feature(fromDate: updated, name: coreType.rawValue)

      case .transitionStateStart:
        if let transitionState = lastArrivalTransitionState {
          feature = BasicFeatureGenerator.feature(fromDate: transitionState.start, name: coreType.rawValue, association: lastArrivalPlaceId)
        }

      case .transitionStateEnd:
        if let transitionState = lastArrivalTransitionState {
          feature = BasicFeatureGenerator.feature(fromDate: transitionState.end, name: coreType.rawValue, association: lastArrivalPlaceId)
        }

      case .transitionStateDuration:
        if let transitionState = lastArrivalTransitionState, let placeId = lastArrivalPlaceId {
          let bins = [0.0, 900.0, 3600.0, 28800.0, 57600.0]
          if let encoded = set.dwellTimesSketch.encode(id: placeId, duration: transitionState.duration, bins: bins) {
            feature = SetFeature(name: coreType.rawValue,
                                 created: Date(),
                                 header: bins.map {
                                   String($0)
                                 },
                                 values: encoded.0,
                                 vector: encoded.1.map {
                                   Float($0)
                                 },
                                 version: 1,
                                 association: placeId)
          }
        }

      case .transitionStateKnown:
        if let transitionState = lastArrivalTransitionState {
          feature = BasicFeatureGenerator.feature(fromBool: transitionState.type == .known, name: coreType.rawValue, association: lastArrivalPlaceId)
        }

      case .checkInOccurrences:
        let bins = [0.0, 900.0, 3600.0, 28800.0, 57600.0, 86400.0]
        if let placeId = lastArrivalPlaceId, let encoded = set.checkInSketch.encode(id: placeId, date: updated, bins: bins) {
          feature = SetFeature(name: coreType.rawValue,
                               created: Date(),
                               header: ["date"],
                               values: encoded.0,
                               vector: encoded.1.map {
                                 Float($0)
                               },
                               version: 1,
                               association: placeId)
        }

      case .checkOutOccurrences:
        let bins = [0.0, 900.0, 3600.0, 28800.0, 57600.0, 86400.0]
        if let placeId = lastArrivalPlaceId, let encoded = set.checkOutSketch.encode(id: placeId, date: updated, bins: bins) {
          feature = SetFeature(name: coreType.rawValue,
                               created: Date(),
                               header: ["date"],
                               values: encoded.0,
                               vector: encoded.1.map {
                                 Float($0)
                               },
                               version: 1,
                               association: placeId)
        }

      case .placeRankMassPercentile:
        if let placeId = lastArrivalPlaceId, let rankMassPercentile = set.placesSketch.rankMassPercentile(forId: placeId) {
          feature = SetFeature(name: coreType.rawValue,
                               created: Date(),
                               header: ["percentile"],
                               values: [rankMassPercentile],
                               vector: [Float(rankMassPercentile)],
                               version: 1,
                               association: placeId)
        }

      case .placeRankOutboundTransitionsPercentile:
        if let placeId = lastArrivalPlaceId, let rankOutboundPercentile = set.transitionsSketch.rankOutboundPercentile(forPlaceId: placeId) {
          feature = SetFeature(name: coreType.rawValue,
                               created: Date(),
                               header: ["percentile"],
                               values: [rankOutboundPercentile],
                               vector: [Float(rankOutboundPercentile)],
                               version: 1,
                               association: placeId)
        }

      case .placeRankInboundTransitionsPercentile:
        if let placeId = lastArrivalPlaceId, let rankInboundPercentile = set.transitionsSketch.rankInboundPercentile(forPlaceId: placeId) {
          feature = SetFeature(name: coreType.rawValue,
                               created: Date(),
                               header: ["percentile"],
                               values: [rankInboundPercentile],
                               vector: [Float(rankInboundPercentile)],
                               version: 1,
                               association: placeId)
        }
      }

      state[coreType.rawValue] = feature
    }

    return (state, updated)
  }

  private func feed() {
    guard let updated = latestUpdate.value else { return }

    // Collect the nets requested features and feed them as a collection
    for net in nets {
      var features: [SetFeature?] = []

      // Core types
      for type in net.config.coreFeatureTypes {
        guard let feature = state[type.rawValue] else { return }
        features.append(feature)
      }

      // Dynamic types
      for type in net.config.dynamicFeatureTypes {
        guard let feature = state[type.0] else { return }
        features.append(feature)
      }

      // Only report complete feature collections
      guard (!features.contains { $0 == nil }) else { return }

      // Feed the net
      if let output = net.feed(collection: SetFeatureCollection(features: features.flatMap { $0 },
                                                                created: updated)) {
        // If it returned a feature, slot it into global state
        state[net.config.name] = output
      }
    }
  }

}
