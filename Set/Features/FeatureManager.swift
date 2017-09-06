import Foundation
import RxSwift

internal enum FeatureType: String {
  case activityState = "activity_state"
  case appInForeground = "app_foreground"
  case arrivalTiming = "arrival_timing"
  case batteryState = "battery_state"
  case checkInOccurrences = "check_in_occurrences"
  case checkOutOccurrences = "check_out_occurrences"
  case currentTime = "current_time"
  case daytimeOccurrenceProp = "daytime_proportion"
  case departureTiming = "departure_timing"
  case dwellDuration = "dwell_duration"  // FIXME: What needs to change since I updated these names??? Issue #175
  case dwellEnd = "dwell_end"  // FIXME: Is this the same as current time now? Issue #176
  case dwellStart = "dwell_start"
  case elevenToThreeProportion = "eleven_to_three_proportion"
  case isWeekend = "is_weekend"
  case medianDwellTime = "median_dwell_time"
  case nineToFiveProportion = "nine_to_five_proportion"
  case partOfDay = "part_of_day"
  case placeRankInboundTransitionsPercentile = "place_rank_inbound_transitions_percentile"
  case rankTotalDurationPercentile = "rank_total_duration_percentile"
  case placeRankOutboundTransitionsPercentile = "place_rank_outbound_transitions_percentile"
  case placeTimeNormality = "place_time_normality"
  case weekdayOccurrenceProp = "weekday_occurrence_proportion"

  // Features will be evaluated in this order (alphabetical)
  static let all = [
    activityState,
    appInForeground,
    arrivalTiming,
    batteryState,
    checkInOccurrences,
    checkOutOccurrences,
    currentTime,
    daytimeOccurrenceProp,
    departureTiming,
    dwellDuration,
    dwellEnd,
    dwellStart,
    elevenToThreeProportion,
    isWeekend,
    medianDwellTime,
    nineToFiveProportion,
    partOfDay,
    placeRankInboundTransitionsPercentile,
    rankTotalDurationPercentile,
    placeRankOutboundTransitionsPercentile,
    placeTimeNormality,
    weekdayOccurrenceProp
  ]

  var vectorLength: Int {
    switch self {
    case .activityState:
      return 5
    case .appInForeground:
      return 2
    case .arrivalTiming:
      return 3
    case .batteryState:
      return 5
    case .checkInOccurrences:
      return 5
    case .checkOutOccurrences:
      return 5
    case .currentTime:
      return 38
    case .daytimeOccurrenceProp:
      return 8
    case .departureTiming:
      return 3
    case .dwellDuration:
      return 5
    case .dwellEnd:
      return 38
    case .dwellStart:
      return 38
    case .elevenToThreeProportion:
      return 1
    case .isWeekend:
      return 1
    case .medianDwellTime:
      return 2
    case .nineToFiveProportion:
      return 1
    case .partOfDay:
      return 4
    case .placeRankInboundTransitionsPercentile:
      return 1
    case .rankTotalDurationPercentile:
      return 1
    case .placeRankOutboundTransitionsPercentile:
      return 1
    case .placeTimeNormality:
      return 3
    case .weekdayOccurrenceProp:
      return 7
    }
  }
}

internal final class FeatureManager: Updatable {

  static func vectorLength(types: [FeatureType]) -> Int {
    var length = 0
    for type in types {
      length += type.vectorLength
    }
    return length
  }

  private(set) var state: [String: SetFeature] = [:]

  lazy private(set) var stateCollection: Observable<SetFeatureCollection> = self.latestStateCollection
    .asObservable()
    .filter { $0 != nil }
    .map { $0! }
    .share()

  let latestStateCollection: Variable<SetFeatureCollection?> = Variable(nil)

  private(set) var nets: [SetNet] = []
  private var disposeBag = DisposeBag()

  init(featureCollection collection: SetFeatureCollection? = nil) {
    if let collection = collection {
      for feature in collection.features {
        state[feature.name] = feature
      }
    }
  }

  func register(net: SetNet) {
    nets.append(net)
  }

  func update() {
    // Generate all core types
    let result = generate(coreTypes: FeatureType.all)

    // Update stored state
    state = result.state

    // Feed registered nets with new features
    feed(updated: result.updated)

    // Update latest state as a feature collection
    var features: [SetFeature] = []
    for (_, feature) in state {
      features.append(feature.copy(withId: feature.name))
    }
    latestStateCollection.value = SetFeatureCollection(features: features, created: result.updated, id: "feature_state")
  }

  func generate(coreTypes: [FeatureType], placeId: String? = nil) -> (state: [String: SetFeature], updated: Date) {
    let updated = now
    var state: [String: SetFeature] = [:]

    let lastArrival = getLatestArrival()
    let lastArrivalId = placeId ?? lastArrival?.id

    // Update the core state features
    for coreType in FeatureType.all {
      let feature: SetFeature?
      switch coreType {

      case .activityState:
        feature = FeatureGenerator.activityState(name: coreType.rawValue)

      case .appInForeground:
        feature = FeatureGenerator.appInForeground(name: coreType.rawValue)

      case .arrivalTiming:
        feature = FeatureGenerator.arrivalTiming(lastArrival?.start, withPlaceId: lastArrivalId, name: coreType.rawValue)

      case .batteryState:
        feature = FeatureGenerator.batteryState(withPlaceId: lastArrivalId,
                                                name: coreType.rawValue)

      case .checkInOccurrences:
        feature = FeatureGenerator.checkInOccurrences(withPlaceId: lastArrivalId,
                                                      fromDate: updated,
                                                      name: coreType.rawValue)

      case .checkOutOccurrences:
        feature = FeatureGenerator.checkOutOccurrences(withPlaceId: lastArrivalId,
                                                       fromDate: updated,
                                                       name: coreType.rawValue)

      case .currentTime:
        feature = BasicFeatureGenerator.feature(fromDate: updated,
                                                name: coreType.rawValue)

      case .daytimeOccurrenceProp:
        feature = FeatureGenerator.daytimeOccurrenceProp(withPlaceId: lastArrivalId, name: coreType.rawValue)

      case .departureTiming:
        feature = FeatureGenerator.departureTiming(updated, withPlaceId: lastArrivalId, name: coreType.rawValue)

      case .dwellDuration:
        feature = FeatureGenerator.dwellDuration(lastArrival?.duration, withPlaceId: lastArrivalId, name: coreType.rawValue)

      case .dwellEnd:
        feature = FeatureGenerator.dwellEnd(updated, withPlaceId: lastArrivalId, name: coreType.rawValue)

      case .dwellStart:
        feature = FeatureGenerator.dwellStart(lastArrival?.start, withPlaceId: lastArrivalId, name: coreType.rawValue)

      case .elevenToThreeProportion:
        feature = FeatureGenerator.elevenToThreeProportion(withPlaceId: lastArrivalId,
                                                           name: coreType.rawValue)

      case .isWeekend:
        feature = FeatureGenerator.isWeekend(fromDate: updated,
                                             name: coreType.rawValue)

      case .medianDwellTime:
        feature = FeatureGenerator.medianDwellTime(withDuration: lastArrival?.duration,
                                                   withPlaceId: lastArrivalId,
                                                   name: coreType.rawValue)

      case .nineToFiveProportion:
        feature = FeatureGenerator.nineToFiveProportion(withPlaceId: lastArrivalId,
                                                        name: coreType.rawValue)

      case .partOfDay:
        feature = FeatureGenerator.partOfDay(fromDate: updated,
                                             name: coreType.rawValue)

      case .placeRankInboundTransitionsPercentile:
        feature = FeatureGenerator.placeRankInboundTransitionsPercentile(withPlaceId: lastArrivalId,
                                                                         name: coreType.rawValue)

      case .rankTotalDurationPercentile:
        feature = FeatureGenerator.rankTotalDurationPercentile(withPlaceId: lastArrivalId,
                                                               name: coreType.rawValue)

      case .placeRankOutboundTransitionsPercentile:
        feature = FeatureGenerator.placeRankOutboundTransitionsPercentile(withPlaceId: lastArrivalId,
                                                                          name: coreType.rawValue)

      case .placeTimeNormality:
        feature = FeatureGenerator.placeTimeNormality(fromDate: updated, withPlaceId: lastArrivalId, name: coreType.rawValue)

      case .weekdayOccurrenceProp:
        feature = FeatureGenerator.weekdayOccurrenceProp(withPlaceId: lastArrivalId,
                                                         name: coreType.rawValue)

      }

      state[coreType.rawValue] = feature
    }

    return (state, updated)
  }

  func getHotBinIndex(forFeature name: String) -> Int? {
    guard let feature = state[name],
          let max = feature.vector.max(),
          let bin = feature.vector.index(of: max)
    else { return nil }
    return bin
  }

  private func getLatestArrival() -> (id: String, start: Date?, duration: TimeInterval)? {
    if SetSDK.instance.locationEnabled.value,
       case .place(let cluster, let begin, _) = SetSDK.instance.locationState.currentState.value {
      return (cluster.id, begin, SetSDK.instance.locationState.currentState.value.duration)
    } else if !SetSDK.instance.locationEnabled.value,
              case .place(let wifi, let begin, _) = SetSDK.instance.wifiLocationState.currentState.value {
      return (wifi.id, begin, SetSDK.instance.wifiLocationState.currentState.value.duration)
    }
    return nil
  }

  private func feed(updated: Date) {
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

      // Feed the net
      let output = net.feed(collection: SetFeatureCollection(features: features.flatMap { $0 },
                                                             created: updated))

      // Slot the output feature into the global state
      state[net.config.name] = output
    }
  }

}
