import Foundation

internal class SetFeatureState {

  enum FeatureTypes: String {
    case transitionStateKnown = "transition_state_known"
    case placeDwellDuration = "place_dwell_duration"

    static let allValues = [
      transitionStateKnown,
      placeDwellDuration
    ]
  }

  private var state: [FeatureTypes: SetFeature?] = [:]
  private var models: [SetModel] = []

  private(set) var updated: Date?

  init() {
    for type in FeatureTypes.allValues {
      state[type] = nil
    }
  }

  func next() {
    updated = Date()
    let set = SetSDK.instance
    guard
      let transitionState = set.checkOutIn.getLastState(),
      let transitionStateId = transitionState.id
      else { return }

    for type in FeatureTypes.allValues {
      var feature: SetFeature?
      switch type {
      case .transitionStateKnown:
        feature = FeatureGenerator<Bool>(name: type.rawValue,
                                            value: transitionState.type == .known).feature()
      case .placeDwellDuration:
        feature = FeatureGenerator<(Durations, String, Double)>(name: type.rawValue,
                                                                   value: (set.dwellTimesSketch, transitionStateId, transitionState.duration)).feature()
      }
      state[type] = feature
    }
    notify()
  }

  func register(model: SetModel) {
    models.append(model)
  }

  private func notify() {
    models.forEach { model in
      var features: [SetFeature?] = []
      for type in model.featureTypes {
        guard let feature = state[type] else { return }
        features.append(feature)
      }
      model.receive(features: features)
    }
  }

}
