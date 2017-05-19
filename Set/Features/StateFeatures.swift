import Foundation

class StateFeatures {

  let set = SetSDK.instance

  let now: FeatureType<Date>
  let transitionState: FeatureType<SetTransitionState>
  let transitionStateId: FeatureType<String>
  let transitionStateDuration: FeatureType<Double>
  let transitionStateEnd: FeatureType<Date>
  let transitionStateKnown: FeatureType<Bool>
  let placeDwellDuration: FeatureType<[Double]>
  let checkInOccurrences: FeatureType<[Double]>
  let checkOutOccurrences: FeatureType<[Double]>

  let nowVector: FeatureVectorType<Date>

  var lastUpdate: Date = Date()

  init() {

    // Create our system features
    now = FeatureType(feature: AnyFeature<Date>(base: Now()))
    transitionState = FeatureType(feature: AnyFeature<SetTransitionState>(base: TransitionState()))
    transitionStateId = FeatureType(feature: AnyFeature<String>(base: TransitionStateId()))
    transitionStateDuration = FeatureType(feature: AnyFeature<Double>(base: TransitionStateDuration()))
    transitionStateEnd = FeatureType(feature: AnyFeature<Date>(base: TransitionStateEnd()))
    transitionStateKnown = FeatureType(feature: AnyFeature<Bool>(base: TransitionStateKnown()))
    placeDwellDuration = FeatureType(feature: AnyFeature<[Double]>(base: PlaceDwellDuration()))
    checkInOccurrences = FeatureType(feature: AnyFeature<[Double]>(base: CheckInOccurrences()))
    checkOutOccurrences = FeatureType(feature: AnyFeature<[Double]>(base: CheckOutOccurrences()))

    // Define our feature vectors
    nowVector = FeatureVectorType(featureVector: AnyFeatureVector<Date>(base: DateFeatureVector(featureType: now)))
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

  func encodeAll() -> Vector {
    return nowVector.encode()
  }

}
