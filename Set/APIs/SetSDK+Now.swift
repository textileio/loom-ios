import Foundation
import CoreLocation

public extension SetSDK {

  internal func getNow() -> (state: State, timestamp: Date) {
    let state: State = .unknown

    // TODO: Re-implement using LocationState

//    guard checkOutIn != nil else { return (state, Date()) }
//    
//    let currentStates = checkOutIn.getCurrent()
//    if let lastKnownTransitionState = currentStates.uncertain ?? currentStates.lastKnown,
//      let lastKnownTransitionStateId = lastKnownTransitionState.id,
//      let lastKnownPlace = placesSketch.find(byId: lastKnownTransitionStateId) {
//
//      // Default state assumes that we have already left
//      var stateBounds: Bounds = .past(start: lastKnownTransitionState.start,
//                                         end: lastKnownTransitionState.end)
//
//      var label: String? = nil
//      if let home = getNamedPlace(type: .home).first, lastKnownPlace.id == home.id {
//        label = home.label
//      }
//
////      let place = SetPlace(id: "C5DC37A3-FD14-40C8-A92B-B1ABD0E3727F",
////                           location: CLLocationCoordinate2D(
////                            latitude: 0.0,
////                            longitude: 0.0),
////                           label: nil)
//      let place = Place(id: lastKnownPlace.id,
//                           location: CLLocationCoordinate2D(
//                            latitude: lastKnownPlace.median[1],
//                            longitude: lastKnownPlace.median[0]),
//                           label: label)
//
//      state = .place(data: (place: place,
//                     bounds: stateBounds,
//                     confidence: 1.0))
//
//      // Check for recent data to see if we are still here
//      if lastKnownTransitionState.end.timeIntervalSinceNow < 60 * 10.0 {
//        // if we are not here, use the predicted next to guess when we leave
//        let prediction = nextFromMarkov(leftId: state.id, duration: state.bounds.duration, time: state.bounds.rawBounds.end, knownEndTime: false)
//          if prediction.count > 0 {
//            let endPrediction = TimePrediction(
//              prediction[0].leftEnd,
//              window: 3600,
//              confidence: prediction[0].probability
//            )
//            stateBounds = .current(start: lastKnownTransitionState.start, end: endPrediction)
//            state = .place(data: (place: place,
//                           bounds: stateBounds,
//                           confidence: 1.0))
//        }
//      }
//    }

    return (state, Date())
  }

}
