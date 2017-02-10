import Foundation
import CoreLocation

public extension SetSDK {

  public func getNow() -> (state: SetState, timestamp: Date) {
    var state: SetState = .unknown

    if let lastKnownTransitionState = checkOutIn.lastKnownState.value,
      let lastKnownTransitionStateId = lastKnownTransitionState.id,
      let lastKnownPlace = placesSketch.find(byId: lastKnownTransitionStateId) {

      // Default state assumes that we have already left
      var stateBounds: SetBounds = .past(start: lastKnownTransitionState.start,
                                         end: lastKnownTransitionState.end)

      if lastKnownTransitionState.end.timeIntervalSinceNow < 60 * 5.0 {
        let endPrediction = getDeparture(fromStateId: lastKnownTransitionStateId,
                                         withStart: lastKnownTransitionState.start,
                                         withEnd: lastKnownTransitionState.end)
        stateBounds = .current(start: lastKnownTransitionState.start, end: endPrediction)
      } else {
        // We're either in an unknown state or lost point updates
      }

      let place = SetPlace(id: lastKnownPlace.id,
                           location: CLLocationCoordinate2D(latitude: lastKnownPlace.median[1],
                                                            longitude: lastKnownPlace.median[0]))
      state = .place(place: place,
                     bounds: stateBounds,
                     confidence: 1.0) // Confidence here refers to the place, the time bounds will have their own confidence levels
    }

    return (state, Date())
  }

}
