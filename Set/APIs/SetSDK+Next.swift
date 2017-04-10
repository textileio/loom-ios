import Foundation
import CoreLocation

public extension SetSDK {
  
  internal func getNext(fromState: SetState, knownEndTime: Bool? = nil) -> (state: SetState, prediction: MarkovPrediction)? {
    switch fromState {
    case .unknown:
      return nil //(.unknown, Date())
    default: break
    }
    // knownEndTime restricts the predictive methods from looking into the future. 
    // in the case that we know you DID just leave (.past), this will try to find the
    // best target given that known.
    var knownEnd = true
    if let ke = knownEndTime {
      knownEnd = ke
    }

    switch fromState.bounds {
    case .unknown:
      return nil //(.unknown, Date())
    case .future:
      if knownEndTime == nil {
        knownEnd = false
      }
    default: break
    }

    let prediction = nextFromMarkov(leftId: fromState.id, duration: fromState.bounds.duration, time: fromState.bounds.rawBounds.end, knownEndTime: knownEnd)

    // if it has values in the array, we have a prediction
    if prediction.count > 0 {
      return (state: fromState, prediction:  prediction[0])
    }
    // otherwise, we couldn't find a good prediction yet
    return nil
  }

  internal func getNext(withDepth depth: SetNextDepth) -> (states: [SetState], timestamp: Date) {
    return getNext(fromState: getNow().state, withDepth: depth)
  }

  public func getNext(fromState: SetState, withDepth depth: SetNextDepth) -> (states: [SetState], timestamp: Date) {
    // to store our results
    var nextStates = [SetState]()
    // figure out what we know of our starting state
    var knownEndTime = true
    switch fromState.bounds {
    case .unknown:
      return ([.unknown], Date())
    case .future:
      knownEndTime = false
    default: break
    }

    var lastState = fromState
    outerLoop: for _ in 0...depth.rawValue {
      // create our next prediction
      print(lastState.id, lastState.bounds.duration, lastState.bounds.rawBounds.end)
      if let prediction = nextFromMarkov(leftId: lastState.id, duration: lastState.bounds.duration, time: lastState.bounds.rawBounds.end, knownEndTime: knownEndTime).first {
        // update our current state with the likely end

        switch(lastState.bounds){
        case let .current(start, _):
          let timePrediction = SetTimePrediction(prediction.leftEnd, window: 15 * 60.0, confidence: prediction.probability)
          lastState = lastState.update(bounds: .current(start: start, end: timePrediction))
        case let .future(start, _):
          if knownEndTime == false {
            // only update it if we didn't already know the last end time (case with getNow input)
            let timePrediction = SetTimePrediction(prediction.leftEnd, window: 15 * 60.0, confidence: prediction.probability)
            lastState = lastState.update(bounds: .future(start: start, end: timePrediction))
          }
        case let .past(start, _):
          lastState = lastState.update(bounds: .past(start: start, end: prediction.leftEnd))
        case .unknown:
          continue
        }
        nextStates.append(lastState) // if we don't want current state, remove this line
        lastState = predictionToState(withPrediction: prediction, withConfidence: lastState.confidence)
        knownEndTime = false
      } else {
        nextStates.append(lastState) // if we don't want current state, remove this line
//        nextStates.append(.unknown)
        break outerLoop
      }
    }

    return (nextStates, Date())
  }

  internal func predictionToState(withPrediction prediction: MarkovPrediction, withConfidence confidence: Double = 1.0) -> SetState {
    // Look up the predicted next place from our existing places
    guard let existingSketchPlace = placesSketch.find(byId: prediction.rightId) else {
      return .unknown
    }
    var label: String? = nil
    if let home = getNamedPlace(.home), existingSketchPlace.id == home.id {
      label = home.label
    }
    // Make the next place for the next state
    let nextPlace = SetPlace(id: existingSketchPlace.id,
                             location: CLLocationCoordinate2D(
                                latitude: existingSketchPlace.median[1],
                                longitude: existingSketchPlace.median[0]),
                             label: label)

    let nextStateBounds: SetBounds = .future(start: prediction.arrival, end: prediction.arrival)

    // Finally, make the next state
    return .place(place: nextPlace,
                  bounds: nextStateBounds,
                  confidence: confidence * prediction.probability)
  }
}
//  internal func getNext(fromState: SetState, withPrediction prediction: MarkovPrediction?) -> SetState {
//    guard let prediction = prediction else {
//      return .unknown
//    }
//    // We have an idea when they'll be at a known state next
//    // We just say with no confidence that the next state will start at that time
//
//    // Look up the predicted next place from our existing places
//    guard let existingSketchPlace = placesSketch.find(byId: prediction.rightId) else {
//      return .unknown
//    }
//
//    var label: String? = nil
//    if let home = getNamedPlace(.home), existingSketchPlace.id == home.id {
//      label = home.label
//    }
//    // Make the next place for the next state
//    let nextPlace = SetPlace(id: existingSketchPlace.id,
//                             location: CLLocationCoordinate2D(
//                                latitude: existingSketchPlace.median[1],
//                                longitude: existingSketchPlace.median[0]),
//                             label: label)
//
////    let nextStateBounds: SetBounds = .future(start: prediction.arrival, end: prediction.arrival)
//
//    // Finally, make the next state
//    return .place(place: nextPlace,
//                  bounds: nextStateBounds,
//                  confidence: fromState.confidence * prediction.probability)
//  }

//}
