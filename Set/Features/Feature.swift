import Foundation

typealias Vector = [Float]

protocol FeatureValue {
  associatedtype T
  var value: T? { get }
  var base: FeatureBase { get }
}

protocol FeatureBase {
  var name: String { get }
  var timestamp: Date { get }

  mutating func update(state: StateFeaturesProtocol)
}

struct AnyFeatureValue<U>: FeatureValue {
  typealias T = U
  var value: U?
  var base: FeatureBase
}

class Feature<T> {
  var value: AnyFeatureValue<T>
  unowned var state: StateFeaturesProtocol

  init(_ state: StateFeatures, base: FeatureBase) {
    self.state = state
    self.value = AnyFeatureValue<T>(value: nil, base: base)
  }

  func update() {
    value.base.update(state: state)
  }

}

//struct IntFeature: FeatureType {
//  let state: StateFeatures
//  let name: String
//  let timestamp: Date
//
//  var value: Int?
//}
//
//struct FloatFeature: FeatureType {
//  let state: StateFeatures
//  let name: String
//  let timestamp: Date
//
//  var value: Float?
//}
//
//struct DoubleFeature: FeatureType {
//  let state: StateFeatures
//  let name: String
//  let timestamp: Date
//
//  var value: Double?
//}
//
//struct StringFeature: FeatureType {
//  let state: StateFeatures
//  let name: String
//  let timestamp: Date
//
//  var value: String?
//}
//
//struct DateFeature: FeatureType {
//  let state: StateFeatures
//  let name: String
//  let timestamp: Date
//
//  var value: Date?
//}
//
//struct BoolFeature: FeatureType {
//  let state: StateFeatures
//  let name: String
//  let timestamp: Date
//
//  var value: Bool?
//}

//struct TransitionStateFeature: FeatureType {
//  let state: StateFeatures
//  let name: String
//  let timestamp: Date
//
//  var value: SetTransitionState?
//}

extension StateFeatures {

  struct TransitionState: FeatureBase {
    let name: String = "transition_state"
    var timestamp: Date = Date()
//    var value: SetTransitionState?

    mutating func update(state: StateFeaturesProtocol) {
      timestamp = Date()
//      value = SetSDK.instance.checkOutIn.getLastState()
    }
  }

  struct TransitionStateId: FeatureBase {
    let name: String = "transition_state_id"
    var timestamp: Date = Date()
//    var value: String?

    mutating func update(state: StateFeaturesProtocol) {
      timestamp = Date()
//      value = state.getFeature(byName: "transition_state").base.value
    }
  }

//  struct TransitionStateDuration: DoubleFeature {
//    let state: StateFeatures
//    let name: String = "transition_state_duration"
//
//    func update() {
//      timestamp = Date()
//      guard
//        let state = SetSDK.instance.checkOutIn.getLastState()
//        else { value = nil; return }
//      value = state.duration
//    }
//  }
//
//  struct TransitionStateEnd: DateFeature {
//    let state: StateFeatures
//    let name: String = "transition_state_end"
//
//    func update() {
//      timestamp = Date()
//      guard
//        let state = SetSDK.instance.checkOutIn.getLastState()
//        else { value = nil; return }
//      value = state.end
//    }
//  }
//
//  struct TransitionStateKnown: BoolFeature {
//    let state: StateFeatures
//    let name: String = "transition_state_known"
//
//    func update() {
//      timestamp = Date()
//      guard
//        let state = SetSDK.instance.checkOutIn.getLastState()
//        else { value = nil; return }
//      value = state.type == .known
//    }
//  }
//
//  struct PlaceDwellDuration: FloatFeature {
//    let state: StateFeatures
//    let name: String = "place_dwell_duration"
//
//    func update() {
//      timestamp = Date()
//      guard
//        let state = SetSDK.instance.checkOutIn.getLastState()
//        else { value = nil; return }
//      value = state.type == .known
//    }
//  }

}
