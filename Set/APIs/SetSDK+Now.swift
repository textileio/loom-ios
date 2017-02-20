import Foundation
import CoreLocation

public extension SetSDK {

  public func getNow() -> (state: SetState, timestamp: Date) {
    var state: SetState = .unknown
    guard checkOutIn != nil else { return (state, Date()) }
    
    if let lastKnownTransitionState = checkOutIn.getCurrent(),
      let lastKnownTransitionStateId = lastKnownTransitionState.id,
      let lastKnownPlace = placesSketch.find(byId: lastKnownTransitionStateId) {

      // Default state assumes that we have already left
      var stateBounds: SetBounds = .past(start: lastKnownTransitionState.start,
                                         end: lastKnownTransitionState.end)

      // Check for recent data to see if we are still here
      if lastKnownTransitionState.end.timeIntervalSinceNow < 60 * 5.0 {
        let endPrediction = getDeparture(fromKnownStateId: lastKnownTransitionStateId,
                                         withEnd: lastKnownTransitionState.end,
                                         withDuration: lastKnownTransitionState.end.timeIntervalSince(lastKnownTransitionState.start)
                                        )
        stateBounds = .current(start: lastKnownTransitionState.start, end: endPrediction)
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
