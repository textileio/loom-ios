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

//  internal func testPlaceFeature() -> [Float] {
//    return PlaceFeature().toVector()
//  }
//
//  internal func testCheckOutFeature() -> [Float] {
//    let placeFeature = PlaceFeature()
//    let checkout = CheckOutFeature(placeFeature)
//
//    return checkout.toVector()
//  }
//
//  internal func testReducer() -> [Float] {
////    let reducer = FeatureReducer(PlaceFeature.self, CheckOutFeature.self)
//    let place = PlaceFeature()
//    let checkout = CheckOutFeature(place)
//
//    var calendar = Calendar.current
//    calendar.timeZone = TimeZone(secondsFromGMT: -6 * 3600)!
//    let date = DateFeature(place.date, calendar: calendar)
//
//    return date.toVector() + place.toVector() + checkout.toVector()
//  }
//
//  internal func testDateFeatures() {
//    var calendar = Calendar.current
//    calendar.timeZone = TimeZone(secondsFromGMT: -6 * 3600)!
//    print(DateFeature(Date(), calendar: calendar).toVector())
//  }

}
