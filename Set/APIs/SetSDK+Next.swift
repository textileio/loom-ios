import Foundation
import CoreLocation

public extension SetSDK {
  
  internal func getNext(fromState: State, knownEndTime knownEnd: Bool? = nil) -> (state: State, prediction: MarkovPrediction)? {
    switch fromState {
    case .unknown:
      return nil
    default: break
    }
    // knownEndTime restricts the predictive methods from looking into the future. 
    // in the case that we know you DID just leave (.past), this will try to find the
    // best target given that known.
    var knownEndTime = false

    switch fromState.bounds {
    case .unknown:
      return nil
    case .past:
      knownEndTime = true
    default: break
    }
    guard let boundsEnd = fromState.bounds.rawBounds.end else { return nil }
    
    if let k = knownEnd {
      knownEndTime = k
    }
    
    let prediction = nextFromMarkov(leftId: fromState.id,
                                    duration: fromState.bounds.duration,
                                    time: boundsEnd,
                                    knownEndTime: knownEndTime)

    // if it has values in the array, we have a prediction
    if prediction.count > 0 {
      return (state: fromState, prediction:  prediction[0])
    }
    // otherwise, we couldn't find a good prediction yet
    return nil
  }

  internal func getNext(withDepth depth: NextDepth) -> (states: [State], timestamp: Date) {
    return getNext(fromState: getNow().state, withDepth: depth, knownEndTime: true)
  }

  internal func getNext(fromState: State, withDepth depth: NextDepth, knownEndTime knownEnd: Bool? = nil) -> (states: [State], timestamp: Date) {
    // to store our results
    var nextStates = [State]()
    // figure out what we know of our starting state
    var knownEndTime = false

    switch fromState.bounds {
    case .unknown:
      return ([.unknown], Date())
    case .past:
      knownEndTime = true
    default: break
    }

    if let k = knownEnd {
      knownEndTime = k
    }

    var lastState = fromState
    outerLoop: for _ in 0...depth.rawValue {
      guard let boundsEnd = lastState.bounds.rawBounds.end else {
        continue
      }
      // create our next prediction
      if let prediction = nextFromMarkov(leftId: lastState.id,
                                         duration: lastState.bounds.duration,
                                         time: boundsEnd,
                                         knownEndTime: knownEndTime).first {
        // update our current state with the likely end
        switch lastState.bounds {
        case let .current(start, _):
          let timePrediction = TimePrediction(prediction.leftEnd, window: 15 * 60.0, confidence: prediction.probability)
          lastState = lastState.update(bounds: .current(start: start, end: timePrediction))
        case let .future(start, _):
          if knownEndTime == false {
            // only update it if we didn't already know the last end time (case with getNow input)
            let timePrediction = TimePrediction(prediction.leftEnd, window: 15 * 60.0, confidence: prediction.probability)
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
        break outerLoop
      }
    }

    return (nextStates, Date())
  }

  internal func predictionToState(withPrediction prediction: MarkovPrediction, withConfidence confidence: Double = 1.0) -> State {
    // Look up the predicted next place from our existing places
    guard let existingSketchPlace = placesSketch.find(byId: prediction.rightId) else {
      return .unknown
    }
    var label: String? = nil
    if let home = getNamedPlace(type: .home).first, existingSketchPlace.id == home.id {
      label = home.label
    } else {
      let works = getNamedPlace(type: .work)
      if works.map({ $0.id }).contains(existingSketchPlace.id) {
        label = works.first?.label
      }
    }
    // Make the next place for the next state
    let nextPlace = Place(id: existingSketchPlace.id,
                          location: CLLocationCoordinate2D(latitude: existingSketchPlace.median[1],
                                                           longitude: existingSketchPlace.median[0]),
                          label: label)

    let nextStateBounds: Bounds = .future(start: prediction.arrival, end: prediction.arrival)

    // Finally, make the next state
    return .place(data: (place: nextPlace,
                  bounds: nextStateBounds,
                  confidence: confidence * prediction.probability))
  }
}

