import Foundation
import CoreLocation

public extension SetSDK {

  /* A simple method for getting the current place as a State
     Does not include any details about predicted end or next place 
  */ 
  public func getState() -> SetState {
    var state: SetState = .unknown
    guard checkOutIn != nil else { return state }

    if let lastKnownTransitionState = checkOutIn.getCurrent(),
      let lastKnownTransitionStateId = lastKnownTransitionState.id,
      let lastKnownPlace = placesSketch.find(byId: lastKnownTransitionStateId) {

      // Default state assumes that we have already left
      let stateBounds: SetBounds = .past(start: lastKnownTransitionState.start,
                                         end: lastKnownTransitionState.end)
      let place = SetPlace(id: lastKnownPlace.id,
                           location: CLLocationCoordinate2D(latitude: lastKnownPlace.median[1],
                                                            longitude: lastKnownPlace.median[0]),
                           label: "")
      state = .place(place: place,
                     bounds: stateBounds,
                     confidence: 1.0)
    }
    return state
  }

  public func getNow() -> (state: SetState, timestamp: Date) {
    var state: SetState = .unknown
    guard checkOutIn != nil else { return (state, Date()) }

    if let lastKnownTransitionState = checkOutIn.getCurrent(),
      let lastKnownTransitionStateId = lastKnownTransitionState.id,
      let lastKnownPlace = placesSketch.find(byId: lastKnownTransitionStateId) {

      // Default state assumes that we have already left
      var stateBounds: SetBounds = .past(start: lastKnownTransitionState.start,
                                         end: lastKnownTransitionState.end)

      var label: String? = nil
      if let home = getHome(), lastKnownPlace.id == home.id {
        label = home.label
      }// Confidence here refers to the place, the time bounds will have their own confidence levels

      let place = SetPlace(id: lastKnownPlace.id,
                           location: CLLocationCoordinate2D(latitude: lastKnownPlace.median[1],
                                                            longitude: lastKnownPlace.median[0]),
                           label: label)

      state = .place(place: place,
                     bounds: stateBounds,
                     confidence: 1.0)

      
      // Check for recent data to see if we are still here
      if lastKnownTransitionState.end.timeIntervalSinceNow < 60 * 5.0 {
        // if we are not here, use the predicted next to guess when we leave
        let next = getNext(fromState: state)
        let leftEnd = next.state.bounds.rawBounds.end
        if leftEnd > lastKnownTransitionState.end {
          let endPrediction = SetTimePrediction(leftEnd, window: 3600, confidence: next.state.confidence)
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
