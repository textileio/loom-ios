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

      // Check for recent data to see if we are still here
      if lastKnownTransitionState.end.timeIntervalSinceNow < 60 * 5.0 {

        // Determine if we have any prior knowledge about this state
        // If not, we'll use FromUnknown to estimate next arrive at a known state
        // If so, we'll estimate departure from this state
        let transitionsFromCount = transitionsSketch.visitationCountFrom(leftId: lastKnownTransitionStateId)
        if transitionsFromCount == 0 {
          let nextKnownPrediction = FromUnknown(places: placesSketch,
                                                checkins: checkInSketch,
                                                transitions: transitionsSketch,
                                                durations: durationsSketch).next(leftId: lastKnownTransitionStateId,
                                                                                 time: lastKnownTransitionState.end)
          if let nextKnownPrediction = nextKnownPrediction {
            // We have an idea when they'll be at a known state next
            // We just say with no confidence that this state will end at that time
            stateBounds = .current(start: lastKnownTransitionState.start, end: nextKnownPrediction.arrival)
          }
        } else {
          let endPrediction = getDeparture(fromKnownStateId: lastKnownTransitionStateId,
                                           withStart: lastKnownTransitionState.start,
                                           withEnd: lastKnownTransitionState.end)
          stateBounds = .current(start: lastKnownTransitionState.start, end: endPrediction)
        }
      }
      var label: String? = nil
      if let home = getHome(), lastKnownPlace.id == home.id {
        label = home.label
      }
      let place = SetPlace(id: lastKnownPlace.id,
                           location: CLLocationCoordinate2D(latitude: lastKnownPlace.median[1],
                                                            longitude: lastKnownPlace.median[0]),
                           label: label)
      
      state = .place(place: place,
                     bounds: stateBounds,
                     confidence: 1.0) // Confidence here refers to the place, the time bounds will have their own confidence levels
    }

    return (state, Date())
  }

}
