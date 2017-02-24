import Foundation
import CoreLocation

public extension SetSDK {
  
  public func getNext(fromState: SetState) -> (state: SetState, timestamp: Date) {
    switch fromState {
    case .unknown:
      return (.unknown, Date())
    default: break
    }
    // knownEndTime restricts the predictive methods from looking into the future. 
    // in the case that we know you DID just leave (.past), this will try to find the
    // best target given that known.
    var knownEndTime = false
    switch fromState.bounds {
    case .unknown:
      return (.unknown, Date())
    case .current:
      knownEndTime = false
    case .past:
      knownEndTime = true
    default: break
    }
    
    // let's go live with no predictions coming out!
//    return (.unknown, Date())

    let prediction = nextFromMarkov(leftId: fromState.id, duration: fromState.bounds.duration, time: fromState.bounds.rawBounds.end, knownEndTime: knownEndTime)

    // if it is not nil, we are at a known place
    if let prediction = prediction {
      // if it has values in the array, we have a prediction
      if prediction.count > 0 {
        return (getNext(fromState: fromState, withPrediction: prediction[0]), Date())
      }
      // otherwise, we couldn't find a good prediction yet
      return (.unknown, Date())
    }

    // We don't have any prior knowledge about this from state
    // So, we'll use FromUnkown to estimate next arrive at a known state
    return (getNext(fromState: fromState,
                    withPrediction: nextFromUnknown(leftId: fromState.id,
                                                    time: fromState.bounds.rawBounds.end, knownEndTime: knownEndTime)), Date())
  }

  public func getNext(withDepth depth: SetNextDepth) -> (states: [SetState], timestamp: Date) {
    return getNext(fromState: getNow().state, withDepth: depth)
  }

  public func getNext(fromState: SetState, withDepth depth: SetNextDepth) -> (states: [SetState], timestamp: Date) {
    var nextStates: [SetState] = [getNext(fromState: fromState).state]
    for i in 1...depth.rawValue-1 {
      nextStates.append(getNext(fromState: nextStates[i-1]).state)
    }

    return (nextStates, Date())
  }

  func getNext(fromState: SetState, withPrediction prediction: FromUnknownPrediction?) -> SetState {
    guard let prediction = prediction else {
      return .unknown
    }
    // We have an idea when they'll be at a known state next
    // We just say with no confidence that the next state will start at that time

    // Look up the predicted next place from our existing places
    guard let existingSketchPlace = placesSketch.find(byId: prediction.rightId) else {
      return .unknown
    }

    var label: String? = nil
    if let home = getHome(), existingSketchPlace.id == home.id {
      label = home.label
    }
    // Make the next place for the next state
    let nextPlace = SetPlace(id: existingSketchPlace.id,
                             location: CLLocationCoordinate2D(latitude: existingSketchPlace.median[1],
                                                              longitude: existingSketchPlace.median[0]),
                             label: label)

    // Because it's known, we can get a prediction for the end of the next state bounds
    let nextStateBoundsEndPrediction = getDeparture(fromKnownStateId: prediction.rightId,
                                                    withEnd: prediction.arrival.date,
                                                    withDuration: 0.0
    )

    // Make the next state bounds
    let nextStateBounds: SetBounds = .future(start: prediction.arrival,
                                             end: nextStateBoundsEndPrediction)

    // Finally, make the next state
    return .place(place: nextPlace,
                  bounds: nextStateBounds,
                  confidence: fromState.confidence * prediction.probability)
  }

  func getNext(fromState: SetState, withPrediction prediction: MarkovPrediction) -> SetState {

    // Look up the predicted next place from our existing places
    guard let existingSketchPlace = placesSketch.find(byId: prediction.rightId) else {
      return .unknown
    }

    var label: String? = nil
    if let home = getHome(), existingSketchPlace.id == home.id {
      label = home.label
    }
    // Make the next place for the next state
    let nextPlace = SetPlace(id: existingSketchPlace.id,
                             location: CLLocationCoordinate2D(latitude: existingSketchPlace.median[1],
                                                              longitude: existingSketchPlace.median[0]),
                             label: label)

    // Get a prediction for the end of the next state bounds
    var nextStateBoundsEndPrediction = getDeparture(fromKnownStateId: nextPlace.id,
                                                    withEnd: fromState.bounds.rawBounds.end + prediction.transitionDuration,
                                                    withDuration: 0.0
    )
    // Make the next state bounds
    var nextStateBounds: SetBounds = .unknown
    switch fromState.bounds {
    case .unknown: break // case is gaurded above, will never be called
    case let .past(_, end):
      nextStateBounds = .future(start: SetTimePrediction(end + prediction.transitionDuration), end: nextStateBoundsEndPrediction)
    case let .current(_, end), let .future(_, end):
      nextStateBoundsEndPrediction.confidence *= end.confidence
      let nextStateBoundsStartPrediction = SetTimePrediction(end.date + prediction.transitionDuration,
                                                             window: end.window,
                                                             confidence: end.confidence)
      nextStateBounds = .future(start: nextStateBoundsStartPrediction, end: nextStateBoundsEndPrediction)
    }

    // Finally, make the next state
    return .place(place: nextPlace,
                  bounds: nextStateBounds,
                  confidence: fromState.confidence * prediction.probability / prediction.normalization)
  }
  
}
