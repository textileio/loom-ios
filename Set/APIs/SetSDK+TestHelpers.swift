import Foundation

internal extension SetSDK {

  internal func getStateInstance() -> (current: SetTransitionState?, last: SetTransitionState?) {
    let currentStates = checkOutIn.getCurrent()
    let lastKnownState = currentStates.uncertain ?? currentStates.lastKnown
    let lastState = checkOutIn.lastState.value
    return (current: lastKnownState, last: lastState)
  }

  internal func getStateInstanceFull() -> (uncertain: SetTransitionState?, known: SetTransitionState?, last: SetTransitionState?) {
    let lastKnownState = checkOutIn.lastKnownState.value
    let uncertainState = checkOutIn.uncertainState.value
    let lastState = checkOutIn.lastState.value
    return (uncertain: uncertainState, known: lastKnownState, last: lastState)
  }

  internal func testPlaceFeature() -> [Any] {
    return PlaceFeature().toVector()
  }

  internal func testCheckOutFeature() -> [Any] {
    let placeFeature = PlaceFeature()
    let checkout = CheckOutFeature(placeFeature)

    return checkout.toVector()
  }

  internal func testReducer() -> [Any] {
    let reducer = FeatureReducer(PlaceFeature.self, CheckOutFeature.self)

    return reducer.toVector()
  }

}
