import Foundation

internal enum FeatureType: String {
  case currentTime = "current_time"
  case transitionStateStart = "transition_state_start"
  case transitionStateEnd = "transition_state_end"
  case transitionStateDuration = "transition_state_duration"
  case transitionStateKnown = "transition_state_known"
  case checkInOccurrences = "check_in_occurrences"
  case checkOutOccurrences = "check_out_occurrences"

  // Features will be evaluated in this order
  static let all = [
    currentTime,
    transitionStateStart,
    transitionStateEnd,
    transitionStateDuration,
    transitionStateKnown,
    checkInOccurrences,
    checkOutOccurrences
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
      return 4
    case .transitionStateKnown:
      return 1
    case .checkInOccurrences:
      return 5
    case .checkOutOccurrences:
      return 5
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
  private var nets: [SetNet] = []

  private(set) var updated: Date?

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

  func next() {
    updated = Date()
    let set = SetSDK.instance

    guard
      let updated = updated,
      let transitionState = set.checkOutIn.getLastArrival(),
      let transitionStateId = transitionState.id
      else { return }

    // Update the core state features
    for coreType in FeatureType.all {
      var feature: SetFeature?
      switch coreType {
      case .currentTime:
        feature = FeatureGenerator.feature(fromDate: updated, name: coreType.rawValue)

      case .transitionStateStart:
        feature = FeatureGenerator.feature(fromDate: transitionState.start, name: coreType.rawValue)

      case .transitionStateEnd:
        feature = FeatureGenerator.feature(fromDate: transitionState.end, name: coreType.rawValue)

      case .transitionStateDuration:
        feature = FeatureGenerator.feature(fromDurationsSketch: set.dwellTimesSketch, placeId: transitionStateId, duration: transitionState.duration, name: coreType.rawValue)

      case .transitionStateKnown:
        feature = FeatureGenerator.feature(fromBool: transitionState.type == .known, name: coreType.rawValue)

      case .checkInOccurrences:
        feature = FeatureGenerator.feature(fromOccurrencesSketch: set.checkInSketch, placeId: transitionStateId, date: updated, name: coreType.rawValue)

      case .checkOutOccurrences:
        feature = FeatureGenerator.feature(fromOccurrencesSketch: set.checkOutSketch, placeId: transitionStateId, date: updated, name: coreType.rawValue)
      }

      state[coreType.rawValue] = feature
    }

    // Feed registered nets with new features
    feed()
  }

  private func feed() {
    guard let updated = updated else { return }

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
      if let output = net.feed(collection: SetFeatureCollection(forNet: net.config.name,
                                                                features: features.flatMap { $0 },
                                                                created: updated)) {
        // If it returned a feature, slot it into global state
        state[net.config.name] = output
      }
    }
  }

}
