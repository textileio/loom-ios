import Foundation
import RxSwift

internal enum FeatureType: String {
  case activityState = "activity_state"
  case arrival = "arrival"
  case batteryState = "battery_state"
  case checkInOccurrences = "check_in_occurrences"
  case checkOutOccurrences = "check_out_occurrences"
  case currentTime = "current_time"
  case departure = "departure"
  case elevenToThreeProportion = "eleven_to_three_proportion"
  case medianDwellTime = "median_dwell_time"
  case movingState = "moving_state"
  case nineToFiveProportion = "nine_to_five_proportion"
  case placeRankInboundTransitionsPercentile = "place_rank_inbound_transitions_percentile"
  case placeRankMassPercentile = "place_rank_mass_percentile"
  case placeRankOutboundTransitionsPercentile = "place_rank_outbound_transitions_percentile"
  case pluggedInState = "plugged_in_state"
  case transitionStateDuration = "transition_state_duration"
  case transitionStateEnd = "transition_state_end"
  case transitionStateKnown = "transition_state_known"
  case transitionStateStart = "transition_state_start"
  case weekdayOccurrenceProp = "weekday_occurrence_proportion"
  case wifiState = "wifi_state"
  case wwanState = "wwan_state"
  case connectivityState = "connectivity_state"

  // Features will be evaluated in this order (alphabetical)
  static let all = [
    activityState,
    arrival,
    batteryState,
    checkInOccurrences,
    checkOutOccurrences,
    currentTime,
    departure,
    elevenToThreeProportion,
    medianDwellTime,
    movingState,
    nineToFiveProportion,
    placeRankInboundTransitionsPercentile,
    placeRankMassPercentile,
    placeRankOutboundTransitionsPercentile,
    pluggedInState, // must be after batteryState
    transitionStateDuration,
    transitionStateEnd,
    transitionStateKnown,
    transitionStateStart,
    weekdayOccurrenceProp,
    wifiState,
    wwanState,
    connectivityState // must be after wifiState and wwanState
  ]

  var vectorLength: Int {
    switch self {
    case .activityState:
      return 5
    case .arrival:
      return 38
    case .batteryState:
      return 5
    case .checkInOccurrences:
      return 5
    case .checkOutOccurrences:
      return 5
    case .connectivityState:
      return 1
    case .currentTime:
      return 38
    case .departure:
      return 38
    case .elevenToThreeProportion:
      return 1
    case .medianDwellTime:
      return 1
    case .movingState:
      return 1
    case .nineToFiveProportion:
      return 1
    case .placeRankInboundTransitionsPercentile:
      return 1
    case .placeRankMassPercentile:
      return 1
    case .placeRankOutboundTransitionsPercentile:
      return 1
    case .pluggedInState:
      return 1
    case .transitionStateDuration:
      return 5
    case .transitionStateEnd:
      return 38
    case .transitionStateKnown:
      return 1
    case .transitionStateStart:
      return 38
    case .weekdayOccurrenceProp:
      return 7
    case .wifiState:
      return 1
    case .wwanState:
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

  private(set) var state: [String: SetFeature] = [:]

  lazy private(set) var stateCollection: Observable<SetFeatureCollection> = self.latestStateCollection
    .asObservable()
    .filter { $0 != nil }
    .map { $0! }
    .share()

  let latestStateCollection: Variable<SetFeatureCollection?> = Variable(nil)

  lazy private var updated: Observable<Date> = self.latestUpdate
      .asObservable()
      .filter { $0 != nil }
      .map { $0! }
      .share()

  let latestUpdate: Variable<Date?> = Variable(nil)

  private(set) var nets: [SetNet] = []
  private var disposeBag = DisposeBag()

  init(featureCollection collection: SetFeatureCollection? = nil) {
    if let collection = collection {
      for feature in collection.features {
        state[feature.name] = feature
      }
      latestUpdate.value = collection.created
    }
  }

  func register(net: SetNet) {
    nets.append(net)

    guard state[net.config.name] == nil else {
      fatalError("A net with that name already exits")
    }
    state[net.config.name] = nil
  }

  func onNext(handler: @escaping ([String: SetFeature]) -> Void) {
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

    // Feed registered nets with new features
    feed(updated: result.updated)

    // Update updated
    latestUpdate.value = result.updated

    // Update latest state as a feature collection
    var features: [SetFeature] = []
    for (_, feature) in state {
      features.append(feature.copy(withId: feature.name))
    }
    latestStateCollection.value = SetFeatureCollection(features: features, created: result.updated, id: "feature_state")
  }

  func generate(coreTypes: [FeatureType], placeId: String? = nil) -> (state: [String: SetFeature], updated: Date) {
    let updated = Date()
    var state: [String: SetFeature] = [:]
    let set = SetSDK.instance

    let lastArrivalTransitionState = set.checkOutIn.getLastArrival()
    let lastArrivalPlaceId = placeId ?? lastArrivalTransitionState?.id
    let reachabilityService = try? DefaultReachabilityService()

    // Update the core state features
    for coreType in FeatureType.all {
      let current: SetFeature? = self.state[coreType.rawValue]
      let feature: SetFeature?
      switch coreType {

      case .activityState:
        feature = FeatureGenerator.activityState(name: coreType.rawValue,
                                                 currentHotBinIndex: getHotBinIndex(forFeature: coreType.rawValue))

      case .arrival:
        feature = FeatureGenerator.arrival(name: coreType.rawValue,
                                           currentFeature: current)

      case .batteryState:
        feature = FeatureGenerator.batteryState(withPlaceId: lastArrivalPlaceId,
                                                name: coreType.rawValue)

      case .checkInOccurrences:
        feature = FeatureGenerator.checkInOccurrences(withPlaceId: lastArrivalPlaceId,
                                                      fromDate: updated,
                                                      name: coreType.rawValue)

      case .checkOutOccurrences:
        feature = FeatureGenerator.checkOutOccurrences(withPlaceId: lastArrivalPlaceId,
                                                       fromDate: updated,
                                                       name: coreType.rawValue)

      case .currentTime:
        feature = BasicFeatureGenerator.feature(fromDate: updated,
                                                name: coreType.rawValue)

      case .departure:
        feature = FeatureGenerator.departure(name: coreType.rawValue,
                                             currentFeature: current)

      case .elevenToThreeProportion:
        feature = FeatureGenerator.elevenToThreeProportion(withPlaceId: lastArrivalPlaceId,
                                                           name: coreType.rawValue)

      case .medianDwellTime:
        feature = FeatureGenerator.medianDwellTime(withPlaceId: lastArrivalPlaceId,
                                                   name: coreType.rawValue)

      case .movingState:
        feature = FeatureGenerator.movingState(name: coreType.rawValue,
                                               currentFeature: current)

      case .nineToFiveProportion:
        feature = FeatureGenerator.nineToFiveProportion(withPlaceId: lastArrivalPlaceId,
                                                        name: coreType.rawValue)

      case .placeRankInboundTransitionsPercentile:
        feature = FeatureGenerator.placeRankInboundTransitionsPercentile(withPlaceId: lastArrivalPlaceId,
                                                                         name: coreType.rawValue)

      case .placeRankMassPercentile:
        feature = FeatureGenerator.placeRankMassPercentile(withPlaceId: lastArrivalPlaceId,
                                                           name: coreType.rawValue)

      case .placeRankOutboundTransitionsPercentile:
        feature = FeatureGenerator.placeRankOutboundTransitionsPercentile(withPlaceId: lastArrivalPlaceId,
                                                                          name: coreType.rawValue)

      case .pluggedInState:
        feature = FeatureGenerator.pluggedInState(name: coreType.rawValue,
                                                  batteryState: state[FeatureType.batteryState.rawValue],
                                                  currentFeature: current)

      case .transitionStateDuration:
        feature = FeatureGenerator.transitionStateDuration(withTransitionState: lastArrivalTransitionState,
                                                           withPlaceId: lastArrivalPlaceId,
                                                           name: coreType.rawValue)

      case .transitionStateEnd:
        feature = FeatureGenerator.transitionStateEnd(withTransitionState: lastArrivalTransitionState,
                                                      withPlaceId: lastArrivalPlaceId,
                                                      name: coreType.rawValue)

      case .transitionStateKnown:
        feature = FeatureGenerator.transitionStateKnown(withTransitionState: lastArrivalTransitionState,
                                                        withPlaceId: lastArrivalPlaceId,
                                                        name: coreType.rawValue)

      case .transitionStateStart:
        feature = FeatureGenerator.transitionStateStart(withTransitionState: lastArrivalTransitionState,
                                                        withPlaceId: lastArrivalPlaceId,
                                                        name: coreType.rawValue)

      case .weekdayOccurrenceProp:
        feature = FeatureGenerator.weekdayOccurrenceProp(withPlaceId: lastArrivalPlaceId,
                                                         name: coreType.rawValue)

      case .wifiState:
        feature = FeatureGenerator.wifiState(withPlaceId: lastArrivalPlaceId,
                                             name: coreType.rawValue,
                                             reachabilityService: reachabilityService,
                                             currentFeature: current)

      case .wwanState:
        feature = FeatureGenerator.wwanState(name: coreType.rawValue,
                                             reachabilityService: reachabilityService,
                                             currentFeature: current)

      case .connectivityState:
        feature = FeatureGenerator.connectivityState(name: coreType.rawValue,
                                                     wifiState: state[FeatureType.wifiState.rawValue],
                                                     wwanState: state[FeatureType.wwanState.rawValue],
                                                     currentFeature: current)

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
