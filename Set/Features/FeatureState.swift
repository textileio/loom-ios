import Foundation
import RxSwift

internal enum FeatureType: String {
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
    let updated = Date()
    let set = SetSDK.instance

    guard
      let transitionState = set.checkOutIn.getLastArrival(),
      let transitionStateId = transitionState.id
      else { return }

    // Update the core state features
    for coreType in FeatureType.all {
      var feature: SetFeature?
      switch coreType {

      case .currentTime:
        feature = BasicFeatureGenerator.feature(fromDate: updated, name: coreType.rawValue)

      case .transitionStateStart:
        feature = BasicFeatureGenerator.feature(fromDate: transitionState.start, name: coreType.rawValue, association: transitionStateId)

      case .transitionStateEnd:
        feature = BasicFeatureGenerator.feature(fromDate: transitionState.end, name: coreType.rawValue, association: transitionStateId)

      case .transitionStateDuration:
        let bins = [0.0, 900.0, 3600.0, 28800.0, 57600.0]
        if let encoded = set.dwellTimesSketch.encode(id: transitionStateId, duration: transitionState.duration, bins: bins) {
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
                               association: transitionStateId)
        } else {
          feature = nil
        }

      case .transitionStateKnown:
        feature = BasicFeatureGenerator.feature(fromBool: transitionState.type == .known, name: coreType.rawValue, association: transitionStateId)

      case .checkInOccurrences:
        let bins = [0.0, 900.0, 3600.0, 28800.0, 57600.0, 86400.0]
        if let encoded = set.checkInSketch.encode(id: transitionStateId, date: updated, bins: bins) {
          feature = SetFeature(name: coreType.rawValue,
                               created: Date(),
                               header: ["date"],
                               values: encoded.0,
                               vector: encoded.1.map {
                                 Float($0)
                               },
                               version: 1,
                               association: transitionStateId)
        } else {
          feature = nil
        }

      case .checkOutOccurrences:
        let bins = [0.0, 900.0, 3600.0, 28800.0, 57600.0, 86400.0]
        if let encoded = set.checkOutSketch.encode(id: transitionStateId, date: updated, bins: bins) {
          feature = SetFeature(name: coreType.rawValue,
                               created: Date(),
                               header: ["date"],
                               values: encoded.0,
                               vector: encoded.1.map {
                                 Float($0)
                               },
                               version: 1,
                               association: transitionStateId)
        } else {
          feature = nil
        }

      case .placeRankMassPercentile:
        if let rankMassPercentile = set.placesSketch.rankMassPercentile(forId: transitionStateId) {
          feature = SetFeature(name: coreType.rawValue,
                               created: Date(),
                               header: ["percentile"],
                               values: [rankMassPercentile],
                               vector: [Float(rankMassPercentile)],
                               version: 1,
                               association: transitionStateId)
        } else {
          feature = nil
        }

      case .placeRankOutboundTransitionsPercentile:
        if let rankOutboundPercentile = set.transitionsSketch.rankOutboundPercentile(forPlaceId: transitionStateId) {
          feature = SetFeature(name: coreType.rawValue,
                               created: Date(),
                               header: ["percentile"],
                               values: [rankOutboundPercentile],
                               vector: [Float(rankOutboundPercentile)],
                               version: 1,
                               association: transitionStateId)
        } else {
          feature = nil
        }

      case .placeRankInboundTransitionsPercentile:
        if let rankInboundPercentile = set.transitionsSketch.rankInboundPercentile(forPlaceId: transitionStateId) {
          feature = SetFeature(name: coreType.rawValue,
                               created: Date(),
                               header: ["percentile"],
                               values: [rankInboundPercentile],
                               vector: [Float(rankInboundPercentile)],
                               version: 1,
                               association: transitionStateId)
        } else {
          feature = nil
        }
      }

      state[coreType.rawValue] = feature
    }

    // Update updated
    self.latestUpdate.value = updated

    // Feed registered nets with new features
    feed()
  }

  private func feed() {
    guard let updated = latestUpdate.value else { return }

    // Collect the nets requested features and feed them as a collection
    for net in nets {
      var features: [SetFeature?] = []

      // Core types
      for type in net.config.coreTypes {
        guard let feature = state[type.rawValue] else { return }
        features.append(feature)
      }

      // Dynamic types
      for type in net.config.dynamicTypes {
        guard let feature = state[type.0] else { return }
        features.append(feature)
      }

      // Only report complete feature collections
      guard (!features.contains { $0 == nil }) else { return }

      // Feed the net
      if let output = net.feed(collection: SetFeatureCollection(target: net.config.name,
                                                                features: features.flatMap { $0 },
                                                                created: updated)) {
        // If it returned a feature, slot it into global state
        state[net.config.name] = output
      }
    }
  }

}
