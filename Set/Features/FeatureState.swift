import Foundation

internal enum FeatureTypes: String {
  case currentTime = "current_time"
  case transitionStateKnown = "transition_state_known"
  case placeDwellDuration = "place_dwell_duration"
  case checkInOccurrences = "check_in_occurrences"
  case checkOutOccurrences = "check_out_occurrences"

  // Features will be evaluated in this order
  static let all = [
    currentTime,
    transitionStateKnown,
    placeDwellDuration,
    checkInOccurrences,
    checkOutOccurrences
  ]
}

internal final class FeatureState {

  private var state: [String: SetFeature?] = [:]
  private var models: [SetModel] = []

  private(set) var updated: Date?

  init() {
    for type in FeatureTypes.all {
      state[type.rawValue] = nil
    }
  }

  func register(model: SetModel) {
    models.append(model)

    guard state[model.name] == nil else {
      fatalError("A model with that name already exits.")
    }
    state[model.name] = nil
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

      case .transitionStateKnown:
        feature = FeatureGenerator<(String, SetTransitionState.StateType)>(
          name: coreType.rawValue,
          data: (transitionStateId, transitionState.type)
          ).feature()

      case .placeDwellDuration:
        feature = FeatureGenerator<(Durations, String, Double)>(
          name: coreType.rawValue,
          data: (set.dwellTimesSketch, transitionStateId, transitionState.duration)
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

    // Feed registered models with new features
    feed()
  }

  private func feed() {
    guard let updated = updated else { return }

    for model in models {
      var features: [SetFeature?] = []
      for type in model.coreTypes {
        guard let feature = state[type.rawValue] else { return }
        features.append(feature)
      }

      // Only report complete feature collections
      guard (!features.contains { $0 == nil }) else { return }

      // Feed the model
      if let output = model.feed(collection: SetFeatureCollection(forModel: model.name,
                                                                  features: features.flatMap { $0 },
                                                                  created: updated)) {
        // If it returned a feature, slot it into global state
        state[model.name] = output
      }
    }
  }

}
