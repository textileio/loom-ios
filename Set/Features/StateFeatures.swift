import Foundation

class StateFeatures {

  let set = SetSDK.instance

  let now: FeatureType<Date>
  let transitionState: FeatureType<SetTransitionState>
  let transitionStateId: FeatureType<String>
  let transitionStateDuration: FeatureType<Double>
  let transitionStateEnd: FeatureType<Date>
  let placeDwellDuration: FeatureType<[Float]>
  let checkInOccurrences: FeatureType<[Float]>
  let checkOutOccurrences: FeatureType<[Float]>

  var lastUpdate: Date = Date()

  init() {
    now = FeatureType(feature: AnyFeature<Date>(base: Now()))
    transitionState = FeatureType(feature: AnyFeature<SetTransitionState>(base: TransitionState()))
    transitionStateId = FeatureType(feature: AnyFeature<String>(base: TransitionStateId()))
    transitionStateDuration = FeatureType(feature: AnyFeature<Double>(base: TransitionStateDuration()))
    transitionStateEnd = FeatureType(feature: AnyFeature<Date>(base: TransitionStateEnd()))
    placeDwellDuration = FeatureType(feature: AnyFeature<[Float]>(base: PlaceDwellDuration()))
    checkInOccurrences = FeatureType(feature: AnyFeature<[Float]>(base: CheckInOccurrences()))
    checkOutOccurrences = FeatureType(feature: AnyFeature<[Float]>(base: CheckOutOccurrences()))
  }

  func update() {
    lastUpdate = Date()

    now.update(state: self)
    transitionState.update(state: self)
    transitionStateId.update(state: self)
    transitionStateDuration.update(state: self)
    transitionStateEnd.update(state: self)
    placeDwellDuration.update(state: self)
    checkInOccurrences.update(state: self)
    checkOutOccurrences.update(state: self)
  }

//  func encode() {
//
//  }

}
