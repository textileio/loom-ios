import Foundation
import RxSwift

internal enum FeatureType: String {
  case batteryState = "battery_state"
  case checkInOccurrences = "check_in_occurrences"
  case checkOutOccurrences = "check_out_occurrences"
  case currentTime = "current_time"
  case medianDwellTime = "median_dwell_time"
  case placeRankInboundTransitionsPercentile = "place_rank_inbound_transitions_percentile"
  case placeRankMassPercentile = "place_rank_mass_percentile"
  case placeRankOutboundTransitionsPercentile = "place_rank_outbound_transitions_percentile"
  case reachabilityState = "reachability_state"
  case transitionStateDuration = "transition_state_duration"
  case transitionStateEnd = "transition_state_end"
  case transitionStateKnown = "transition_state_known"
  case transitionStateStart = "transition_state_start"
  case weekdayOccurrenceProp = "weekday_occurrence_proportion"

  // Features will be evaluated in this order (alphabetical)
  static let all = [
    batteryState,
    checkInOccurrences,
    checkOutOccurrences,
    currentTime,
    medianDwellTime,
    placeRankInboundTransitionsPercentile,
    placeRankMassPercentile,
    placeRankOutboundTransitionsPercentile,
    reachabilityState,
    transitionStateDuration,
    transitionStateEnd,
    transitionStateKnown,
    transitionStateStart,
    weekdayOccurrenceProp
  ]

  var vectorLength: Int {
    switch self {
    case .batteryState:
      return 5
    case .checkInOccurrences:
      return 5
    case .checkOutOccurrences:
      return 5
    case .currentTime:
      return 38
    case .medianDwellTime:
      return 1
    case .reachabilityState:
      return 2
    case .placeRankInboundTransitionsPercentile:
      return 1
    case .placeRankMassPercentile:
      return 1
    case .placeRankOutboundTransitionsPercentile:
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
    guard
      let transitionState = SetSDK.instance.checkOutIn.getLastArrival(),
      let transitionStateId = transitionState.id
      else { return }

    // Generate all core types
    let result = generate(coreTypes: FeatureType.all, placeId: transitionStateId, transitionState: transitionState)

    // Update stored state
    state = result.state

    // Update updated
    latestUpdate.value = result.updated

    // Feed registered nets with new features
    feed()
  }

  func generate(coreTypes: [FeatureType], placeId: String, transitionState: SetTransitionState? = nil) -> (state: [String: SetFeature?], updated: Date) {
    let updated = Date()
    var state: [String: SetFeature?] = [:]

    // Update the core state features
    for coreType in FeatureType.all {
      var feature: SetFeature?
      switch coreType {

      case .batteryState:
        feature = FeatureGenerator.batteryState(withPlaceId: placeId, name: coreType.rawValue)

      case .checkInOccurrences:
        feature = FeatureGenerator.checkInOccurrences(withPlaceId: placeId, fromDate: updated, name: coreType.rawValue)

      case .checkOutOccurrences:
        feature = FeatureGenerator.checkOutOccurrences(withPlaceId: placeId, fromDate: updated, name: coreType.rawValue)

      case .currentTime:
        feature = BasicFeatureGenerator.feature(fromDate: updated, name: coreType.rawValue)

      case .medianDwellTime:
        feature = FeatureGenerator.medianDwellTime(withPlaceId: placeId, name: coreType.rawValue)

      case .placeRankInboundTransitionsPercentile:
        feature = FeatureGenerator.placeRankInboundTransitionsPercentile(withPlaceId: placeId, name: coreType.rawValue)

      case .placeRankMassPercentile:
        feature = FeatureGenerator.placeRankMassPercentile(withPlaceId: placeId, name: coreType.rawValue)

      case .placeRankOutboundTransitionsPercentile:
        feature = FeatureGenerator.placeRankOutboundTransitionsPercentile(withPlaceId: placeId, name: coreType.rawValue)

      case .reachabilityState:
        feature = FeatureGenerator.reachabilityState(withPlaceId: placeId, name: coreType.rawValue)

      case .transitionStateDuration:
        feature = FeatureGenerator.transitionStateDuration(withTransitionState: transitionState, withPlaceId: placeId, name: coreType.rawValue)

      case .transitionStateEnd:
        feature = FeatureGenerator.transitionStateEnd(withTransitionState: transitionState, withPlaceId: placeId, name: coreType.rawValue)

      case .transitionStateKnown:
        feature = FeatureGenerator.transitionStateKnown(withTransitionState: transitionState, withPlaceId: placeId, name: coreType.rawValue)

      case .transitionStateStart:
        feature = FeatureGenerator.transitionStateStart(withTransitionState: transitionState, withPlaceId: placeId, name: coreType.rawValue)

      case .weekdayOccurrenceProp:
        feature = FeatureGenerator.weekdayOccurrenceProp(withPlaceId: placeId, name: coreType.rawValue)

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
