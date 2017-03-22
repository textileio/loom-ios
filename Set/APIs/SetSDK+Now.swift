import Foundation
import CoreLocation

public extension SetSDK {

  internal func getNow() -> (state: SetState, timestamp: Date) {
    var state: SetState = .unknown
    guard checkOutIn != nil else { return (state, Date()) }

    let currentStates = checkOutIn.getCurrent()
    if let lastKnownTransitionState = currentStates.uncertain ?? currentStates.lastKnown,
      let lastKnownTransitionStateId = lastKnownTransitionState.id,
      let lastKnownPlace = placesSketch.find(byId: lastKnownTransitionStateId) {

      // Default state assumes that we have already left
      var stateBounds: SetBounds = .past(start: lastKnownTransitionState.start,
                                         end: lastKnownTransitionState.end)

      var label: String? = nil
      if let home = getNamedPlace(.home), lastKnownPlace.id == home.id {
        label = home.label
      }

      let place = SetPlace(id: lastKnownPlace.id,
             location: CLLocationCoordinate2D(
                  latitude: lastKnownPlace.median[1],
                  longitude: lastKnownPlace.median[0]),
             label: label)

      state = .place(place: place,
                     bounds: stateBounds,
                     confidence: 1.0)

      // Check for recent data to see if we are still here
      if lastKnownTransitionState.end.timeIntervalSinceNow < 60 * 5.0 {
        // if we are not here, use the predicted next to guess when we leave
        let prediction = nextFromMarkov(leftId: state.id, duration: state.bounds.duration, time: state.bounds.rawBounds.end, knownEndTime: false)
        // if it is not nil, we are at a known place
        if let prediction = prediction {
          // if it has values in the array, we have a prediction
          if prediction.count > 0 {
            let endPrediction = SetTimePrediction(
              prediction[0].leftEnd,
              window: 3600,
              confidence: prediction[0].probability
            )
            stateBounds = .current(start: lastKnownTransitionState.start, end: endPrediction)
            state = .place(place: place,
                           bounds: stateBounds,
                           confidence: 1.0)
          }
        } else if let fromUknown = nextFromUnknown(leftId: state.id,
                                           time: state.bounds.rawBounds.end,
                                           knownEndTime: false) {
            let endPrediction = SetTimePrediction(
              fromUknown.leftEnd,
              window: 3600,
              confidence: fromUknown.probability
            )
            stateBounds = .current(start: lastKnownTransitionState.start, end: endPrediction)
            state = .place(place: place,
                           bounds: stateBounds,
                           confidence: 1.0)
        }
      }
    }

    return (state, Date())
  }

}
