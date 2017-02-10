import Foundation
import CoreLocation

public extension SetSDK {

  public func getNext() -> (state: SetState, timestamp: Date) {
    return getNext(fromState: getNow().state)
  }

  public func getNext(withDepth depth: Int) -> (states: [SetState], timestamp: Date) {
    guard 1...5 ~= depth else {
      fatalError("getNext(withDepth:) depth must be between 1 and 5.")
    }

    var nextStates: [SetState] = [getNext().state]
    for i in 1...depth-1 {
      nextStates.append(getNext(fromState: nextStates[i-1]).state)
    }

    return (nextStates, Date())
  }

  internal func getNext(fromState: SetState) -> (state: SetState, timestamp: Date) {
    guard case .unknown = fromState else {
      return (.unknown, Date())
    }
    guard case .unknown = fromState.bounds else {
      return (.unknown, Date())
    }

    // Get a prediction from our semi-Markov model
    let prediction = Markov(transitions: transitionsSketch, durations: durationsSketch)
      .next(leftId: fromState.id, duration: fromState.bounds.duration, extendableDuration: false)

    return (getNext(fromState: fromState, withPrediction: prediction), Date())
  }

  internal func getNext(fromState: SetState, withPrediction prediction: MarkovPrediction) -> SetState {

    // Look up the predicted next place from our existing places
    guard let existingSketchPlace = placesSketch.find(byId: prediction.rightId) else {
      return .unknown
    }

    // Make the next place for the next state
    let nextPlace = SetPlace(id: existingSketchPlace.id,
                             location: CLLocationCoordinate2D(latitude: existingSketchPlace.median[1],
                                                              longitude: existingSketchPlace.median[0]))

    // Get a prediction for the end of the next state bounds
    var nextStateBoundsEndPrediction = getDeparture(fromStateId: nextPlace.id,
                                                    withStart: fromState.bounds.rawBounds.start,
                                                    withEnd: fromState.bounds.rawBounds.end)

    // Make the next state bounds
    var nextStateBounds: SetBounds = .unknown
    switch fromState.bounds {
    case .unknown: break // case is gaurded above, will never be called
    case let .past(_, end):
      nextStateBounds = .future(start: SetTimePrediction(end), end: nextStateBoundsEndPrediction)
    case let .current(_, end), let .future(_, end):
      nextStateBoundsEndPrediction.confidence *= end.confidence
      nextStateBounds = .future(start: end, end: nextStateBoundsEndPrediction)
    }

    // Finally, make the next state
    return .place(place: nextPlace,
                       bounds: nextStateBounds,
                       confidence: fromState.confidence * prediction.probability / prediction.normalization)
  }

}
