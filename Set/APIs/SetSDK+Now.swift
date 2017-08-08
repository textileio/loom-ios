import Foundation
import CoreLocation

public extension SetSDK {

  internal func getNow() -> (state: PlaceContextState?, timestamp: Date) {
    // TODO: Reimplement this with LocationState
    // Issue #171
//    var state: PlaceContextState?
//    guard checkOutIn != nil else { return (state, Date()) }
//
//    let currentStates = checkOutIn.getCurrent()
//    if let lastKnownTransitionState = currentStates.uncertain ?? currentStates.lastKnown,
//      let lastKnownTransitionStateId = lastKnownTransitionState.id,
//      let lastKnownPlace = placesSketch.find(byId: lastKnownTransitionStateId) {
//
//      // Default state assumes that we have already left
//      var stateBounds: Bounds = .past(start: lastKnownTransitionState.start,
//                                      end: lastKnownTransitionState.end)
//
//      var label: String? = nil
//      if let home = getNamedPlace(type: .home).first, lastKnownPlace.id == home.id {
//        label = home.label
//      }
//
//      let place = Place(id: lastKnownPlace.id,
//                        location: CLLocationCoordinate2D(latitude: lastKnownPlace.median[1],
//                                                         longitude: lastKnownPlace.median[0]),
//                        label: label)
//
//      state = PlaceContextState(bounds: stateBounds, confidence: 1.0, place: place)
//
//      // Check for recent data to see if we are still here
//      if let end = state?.bounds.rawBounds.end,
//         let id = state?.place.id,
//         lastKnownTransitionState.end.timeIntervalSinceNow < 60 * 10.0 {
//
//        // If we are here, use the predicted next to guess when we leave
//        let prediction = nextFromMarkov(leftId: id, duration: state?.bounds.duration, time: end, knownEndTime: false)
//        if prediction.count > 0 {
//          let endPrediction = DatePrediction(prediction[0].leftEnd, window: 3600, confidence: prediction[0].probability)
//          stateBounds = .current(start: lastKnownTransitionState.start, end: endPrediction)
//          state = PlaceContextState(bounds: stateBounds, confidence: 1.0, place: place)
//        }
//      }
//    }

    return (nil, Date())
  }

}
