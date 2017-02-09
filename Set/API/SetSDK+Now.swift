import Foundation
import CoreLocation

public extension SetSDK {

  public func getNow() -> (state: SetState, timestamp: Date) {
    var state: SetState = .unknown

    if let lastKnownState = checkOutIn.lastKnownState.value,
      let lastKnownPlace = placesSketch.places.filter({$0.id == lastKnownState.id}).first {

      // Default state assums that we have already left
      var stateBounds: SetBounds = .past(start: lastKnownState.start,
                                         end: lastKnownState.end)

      // This method should be improved when point data allows us to check a user out of a State
      // Right now, the best method is just to see if we have information very recently
      // and if so, assume that means the user is still there
      // Filter by 5 minutes
      if lastKnownState.end.timeIntervalSinceNow < 60 * 5.0 {
        if let endPrediction = getDeparture(fromState: lastKnownState, withWindow: 300.0) {
          stateBounds = .current(start: lastKnownState.start, end: endPrediction)
        }
      } else {

        // We have never been to the current place before...
        // TODO: Sample other similar places to find the probable duration
      }

<<<<<<< HEAD
      let place = SetPlace(location: CLLocation(latitude: lastKnownPlace.median[1],
                                                longitude: lastKnownPlace.median[0]))
      state = .place(place: place, bounds: stateBounds)
=======
      let place = SetPlace(location: CLLocationCoordinate2D(latitude: lastKnownPlace.median[1],
                                                            longitude: lastKnownPlace.median[0]))
      state = .place(state: place, bounds: stateBounds)
>>>>>>> master
    }

    return (state, Date())
  }

}

