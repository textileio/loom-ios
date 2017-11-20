import Foundation
import CoreLocation

public extension SetSDK {
  
  internal func getNext(fromState: PlaceContextState?, knownEndTime knownEnd: Bool? = nil) -> (state: PlaceContextState?, prediction: MarkovPrediction)? {
    guard
      let fromState = fromState,
      let boundsEnd = fromState.bounds.rawBounds.end
      else { return nil }
    if case .unknown = fromState.bounds { return  nil }

    // knownEndTime restricts the predictive methods from looking into the future.
    // in the case that we know you DID just leave (.past), this will try to find the
    // best target given that known.
    var knownEndTime = false
    if case .past = fromState.bounds {
      knownEndTime = true
    }

    let prediction = nextFromMarkov(leftId: fromState.place.id,
                                    duration: fromState.bounds.duration,
                                    time: boundsEnd,
                                    knownEndTime: knownEnd ?? knownEndTime)

    // if it has values in the array, we have a prediction
    if prediction.count > 0 {
      return (state: fromState, prediction:  prediction[0])
    }
    // otherwise, we couldn't find a good prediction yet
    return nil
  }

  internal func getNext(withDepth depth: StateDepth) -> (states: [PlaceContextState?], timestamp: Date) {
    return getNext(fromState: getNow().state, withDepth: depth, knownEndTime: true)
  }

  internal func getNext(fromState: PlaceContextState?, withDepth depth: StateDepth, knownEndTime knownEnd: Bool? = nil) -> (states: [PlaceContextState?], timestamp: Date) {
    guard let state = fromState else { return ([nil], now) }
    if case .unknown = state.bounds { return  ([nil], now) }

    // to store our results
    var nextStates = [PlaceContextState?]()

    // figure out what we know of our starting state
    var knownEndTime = false
    if case .past = state.bounds {
      knownEndTime = true
    }
    knownEndTime = knownEnd ?? knownEndTime

    var lastState = fromState
    outerLoop: for _ in 0...depth.rawValue {
      guard let lastStateInner = lastState, let boundsEnd = lastStateInner.bounds.rawBounds.end else {
        continue
      }
      // create our next prediction
      if let prediction = nextFromMarkov(leftId: lastStateInner.place.id,
                                         duration: lastStateInner.bounds.duration,
                                         time: boundsEnd,
                                         knownEndTime: knownEndTime).first {
        // update our current state with the likely end
        switch lastStateInner.bounds {
        case let .current(start, _):
          let timePrediction = DatePrediction(prediction.leftEnd, window: 15 * 60.0, confidence: prediction.probability)
          lastState = PlaceContextState(bounds: .current(start: start, end: timePrediction), confidence: lastStateInner.confidence, place: lastStateInner.place)
        case let .future(start, _):
          if knownEndTime == false {
            // only update it if we didn't already know the last end time (case with getNow input)
            let timePrediction = DatePrediction(prediction.leftEnd, window: 15 * 60.0, confidence: prediction.probability)
            lastState = PlaceContextState(bounds: .future(start: start, end: timePrediction), confidence: lastStateInner.confidence, place: lastStateInner.place)
          }
        case let .past(start, _):
          lastState = PlaceContextState(bounds: .past(start: start, end: prediction.leftEnd), confidence: lastStateInner.confidence, place: lastStateInner.place)
        case .unknown:
          continue
        }
        nextStates.append(lastStateInner) // if we don't want current state, remove this line
        lastState = predictionToState(withPrediction: prediction, withConfidence: lastStateInner.confidence)
        knownEndTime = false
      } else {
        nextStates.append(lastStateInner) // if we don't want current state, remove this line
        break outerLoop
      }
    }

    return (nextStates, now)
  }

  internal func predictionToState(withPrediction prediction: MarkovPrediction, withConfidence confidence: Double = 1.0) -> PlaceContextState? {
    // Look up the predicted next place from our existing places
    guard let existingSketchPlace = clustersSketch.find(byId: prediction.rightId) else {
      return nil
    }
    var label: String? = nil
    if let home = getNamedPlace(type: .home).first, existingSketchPlace.id == home.id {
      label = home.labels.first
    } else {
      let works = getNamedPlace(type: .work)
      if works.map({ $0.id }).contains(existingSketchPlace.id) {
        label = works.first?.labels.first
      }
    }
    // Make the next place for the next state
    var labels: [String] = []
    if let label = label {
      labels = [label]
    }
    let nextPlace = Place(id: existingSketchPlace.id,
                          location: CLLocationCoordinate2D(latitude: existingSketchPlace.median[1],
                                                           longitude: existingSketchPlace.median[0]),
                          labels: labels)

    let nextStateBounds: Bounds = .future(start: prediction.arrival, end: prediction.arrival)

    // Finally, make the next state
    return PlaceContextState(bounds: nextStateBounds, confidence: confidence * prediction.probability, place: nextPlace)
  }
}

