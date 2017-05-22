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

  private var state: [FeatureTypes: SetFeature?] = [:]
  private var models: [SetModel] = []

  private(set) var updated: Date?

  init() {
    for type in FeatureTypes.all {
      state[type] = nil
    }
  }

  func register(model: SetModel) {
    models.append(model)
  }

  func next() {
    updated = Date()
    let set = SetSDK.instance
    guard
      let transitionState = set.checkOutIn.getLastState(),
      let transitionStateId = transitionState.id
      else { return }

    for type in FeatureTypes.all {
      var feature: SetFeature?
      switch type {
      case .currentTime:
        feature = FeatureGenerator<Date>(type: type, value: updated!).feature()

      case .transitionStateKnown:
        feature = FeatureGenerator<(String, SetTransitionState.StateType)>(
          type: type,
          value: (transitionStateId, transitionState.type)
          ).feature()

      case .placeDwellDuration:
        feature = FeatureGenerator<(Durations, String, Double)>(
          type: type,
          value: (set.dwellTimesSketch, transitionStateId, transitionState.duration)
          ).feature()

      case .checkInOccurrences:
        feature = FeatureGenerator<(Occurrences, String, Date)>(
          type: type,
          value: (set.checkInSketch, transitionStateId, transitionState.end)
          ).feature()

      case .checkOutOccurrences:
        feature = FeatureGenerator<(Occurrences, String, Date)>(
          type: type,
          value: (set.checkOutSketch, transitionStateId, transitionState.end)
          ).feature()
      }

      state[type] = feature
    }

    // Notify registered models with new features
    notify()
  }

  private func notify() {
    guard let updated = updated else { return }
    for model in models {
      var features: [SetFeature?] = []
      for type in model.featureTypes {
        guard let feature = state[type] else { return }
        features.append(feature)
      }

      // Only report complete feature collections
      guard (!features.contains { $0 == nil }) else { return }

      model.add(collection: SetFeatureCollection(forModel: model.name,
                                                 features: features.flatMap { $0 }, created: updated))
    }
  }

}
