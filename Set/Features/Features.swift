import Foundation

protocol Feature {
  associatedtype T
  var value: T? { get }
  func update(state: StateFeatures)
}

protocol Vector {
  var encoded: [Float] { get }
}

class AnyFeature<U>: Feature {
  typealias T = U
  var value: U?

  let _update: (StateFeatures) -> Void

  init<Base: Feature>(base: Base) where Base.T == U {
    _update = base.update
  }

  func update(state: StateFeatures) {
    return _update(state)
  }
}

class FeatureType<T> {
  var feature: AnyFeature<T>
  var timestamp: Date = Date()

  init(feature: AnyFeature<T>) {
    self.feature = feature
  }

  func update(state: StateFeatures) {
    timestamp = Date()
    feature.update(state: state)
  }
}

extension StateFeatures {

  class Now: Feature, Vector {
    typealias T = Date
    var value: T?
    var encoded: [Float] {
      guard let value = value else {
        return []
      }
      return value.encode()
    }

    func update(state: StateFeatures) {
      value = state.lastUpdate
    }
  }

  class TransitionState: Feature {
    typealias T = SetTransitionState
    var value: T?

    func update(state: StateFeatures) {
      value = state.set.checkOutIn.lastState.value
    }
  }

  class TransitionStateId: Feature {
    typealias T = String
    var value: T?

    func update(state: StateFeatures) {
      value = state.transitionState.feature.value?.id
    }
  }

  class TransitionStateDuration: Feature {
    typealias T = Double
    var value: T?

    func update(state: StateFeatures) {
      value = state.transitionState.feature.value?.duration
    }
  }

  class TransitionStateEnd: Feature {
    typealias T = Date
    var value: T?

    func update(state: StateFeatures) {
      value = state.transitionState.feature.value?.end
    }
  }

  class TransitionStateKnown: Feature, Vector {
    typealias T = Bool
    var value: T?
    var encoded: [Float] {
      guard let value = value else {
        return []
      }
      return [Float(value ? 1: 0)]
    }

    func update(state: StateFeatures) {
      value = state.transitionState.feature.value?.type == .known
    }
  }

  class PlaceDwellDuration: Feature, Vector {
    typealias T = [Float]
    var value: T?
    var encoded: [Float] {
      guard let value = value else {
        return []
      }
      return value
    }

    func update(state: StateFeatures) {
      guard
        let id = state.transitionStateId.feature.value,
        let duration = state.transitionStateDuration.feature.value
        else { value = nil; return }
      value = state.set.dwellTimesSketch.encode(forStateId: id, currentDuration: duration)
    }
  }

  class CheckInOccurrences: Feature, Vector {
    typealias T = [Float]
    var value: T?
    var encoded: [Float] {
      guard let value = value else {
        return []
      }
      return value
    }

    func update(state: StateFeatures) {
      guard
        let id = state.transitionStateId.feature.value,
        let now = state.now.feature.value
        else { value = nil; return }
      value = state.set.checkInSketch.encode(forStateId: id, date: now)
    }
  }

  class CheckOutOccurrences: Feature, Vector {
    typealias T = [Float]
    var value: T?
    var encoded: [Float] {
      guard let value = value else {
        return []
      }
      return value
    }

    func update(state: StateFeatures) {
      guard
        let id = state.transitionStateId.feature.value,
        let now = state.now.feature.value
        else { value = nil; return }
      value = state.set.checkOutSketch.encode(forStateId: id, date: now)
    }
  }

}
