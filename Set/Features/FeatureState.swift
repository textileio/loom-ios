import Foundation

internal enum FeatureTypes: String {
  case currentTime = "current_time"
  case transitionStateStart = "transition_state_start"
  case transitionStateEnd = "transition_state_end"
  case transitionStateKnown = "transition_state_known"
  case transitionStateDuration = "transition_state_duration"
  case checkInOccurrences = "check_in_occurrences"
  case checkOutOccurrences = "check_out_occurrences"

  // Features will be evaluated in this order
  static let all = [
    currentTime,
    transitionStateStart,
    transitionStateEnd,
    transitionStateKnown,
    transitionStateDuration,
    checkInOccurrences,
    checkOutOccurrences
  ]
}

internal final class FeatureState {

  private var state: [String: SetFeature?] = [:]
  private var nets: [SetNet] = []

  private(set) var updated: Date?

  init() {
    for type in FeatureTypes.all {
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

  func next() {
    updated = Date()
    let set = SetSDK.instance

    guard
      let transitionState = set.checkOutIn.getLastState(),
      let transitionStateId = transitionState.id
      else { return }

    for coreType in FeatureTypes.all {
      var feature: SetFeature?
      switch coreType {
      case .currentTime:
        feature = FeatureGenerator<Date>(
          name: coreType.rawValue,
          data: updated!
          ).feature()

      case .transitionStateStart:
        feature = FeatureGenerator<Date>(
          name: coreType.rawValue,
          data: transitionState.start
          ).feature()

      case .transitionStateEnd:
        feature = FeatureGenerator<Date>(
          name: coreType.rawValue,
          data: transitionState.end
          ).feature()

      case .transitionStateDuration:
        feature = FeatureGenerator<(Durations, String, Double)>(
          name: coreType.rawValue,
          data: (set.dwellTimesSketch, transitionStateId, transitionState.duration)
          ).feature()

      case .transitionStateKnown:
        feature = FeatureGenerator<Bool>(
          name: coreType.rawValue,
          data: transitionState.type == .known
          ).feature()

      case .checkInOccurrences:
        feature = FeatureGenerator<(Occurrences, String, Date)>(
          name: coreType.rawValue,
          data: (set.checkInSketch, transitionStateId, transitionState.end)
          ).feature()

      case .checkOutOccurrences:
        feature = FeatureGenerator<(Occurrences, String, Date)>(
          name: coreType.rawValue,
          data: (set.checkOutSketch, transitionStateId, transitionState.end)
          ).feature()
      }

      state[coreType.rawValue] = feature
    }

    // Feed registered nets with new features
    feed()
  }

  private func feed() {
    guard let updated = updated else { return }

    for net in nets {
      var features: [SetFeature?] = []
      for type in net.config.coreTypes {
        guard let feature = state[type.rawValue] else { return }
        features.append(feature)
      }

      // Only report complete feature collections
      guard (!features.contains { $0 == nil }) else { return }

      // Feed the net
      if let output = net.feed(collection: SetFeatureCollection(forNet: net.config.name,
                                                                features: features.flatMap { $0 },
                                                                created: updated)) {
        // If it returned a feature, slot it into global state
        state[net.config.name] = output
      }
    }
  }

}
