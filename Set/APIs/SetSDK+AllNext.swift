import Foundation
import CoreLocation

public extension SetSDK {

  internal func getAllNext(fromState: SetState, limit: Int? = 3) -> (states: [SetState], timestamp: Date) {
    switch fromState {
    case .unknown:
      return ([], Date())
    default: break
    }
    switch fromState.bounds {
    case .unknown:
      return ([], Date())
    default: break
    }
    var nextStates: [SetState] = []

    // Try to get predictions from our semi-Markov model
    //    let predictions = Markov(places: placesSketch, transitions: transitionsSketch, durations: durationsSketch)
    //      .allNext(leftId: fromState.id, duration: fromState.bounds.duration)

    let predictions = allNextFromMarkov(leftId: fromState.id, duration: fromState.bounds.duration, time: fromState.bounds.rawBounds.end)

    let predictionLimit = limit ?? Int.max
    for i in 0..<min(predictions.count, predictionLimit) {
      let prediction = predictions[i]
      nextStates.append(getNextEnd(fromState: fromState, withPrediction: prediction))
    }
    return (nextStates, Date())
  }

  internal func getAllNext(withDepth depth: SetNextDepth) -> (states: [[SetState]], timestamp: Date) {
    return getAllNext(fromState: getNow().state, withDepth: depth)
  }

  internal func getAllNext(fromState: SetState, withDepth depth: SetNextDepth) -> (states: [[SetState]], timestamp: Date) {
    var allNextStates: [[SetState]] = getAllNext(fromState: fromState).states.map { [$0] }
    for i in 0..<allNextStates.count {
      if let initState = allNextStates[i].first {
        for state in getNext(fromState: initState, withDepth: depth).states {
          allNextStates[i].append(state)
        }
      }
    }
    return (allNextStates, Date())
  }
  
  internal func getNextEnd(fromState: SetState, withPrediction prediction: MarkovPrediction?) -> SetState {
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
    if let home = getNamedPlace(.home), existingSketchPlace.id == home.id {
      label = home.label
    }
    // Make the next place for the next state
    let nextPlace = SetPlace(id: existingSketchPlace.id,
                             location: CLLocationCoordinate2D(
                                latitude: existingSketchPlace.median[1],
                                longitude: existingSketchPlace.median[0]),
                             label: label)

    var nextBounds = SetTimePrediction(prediction.arrival.date, window: 15 * 60.0, confidence: 0.0)
    if let p = nextFromMarkov(leftId: prediction.rightId, duration: 0.0, time: prediction.arrival.date, knownEndTime: false).first {
      nextBounds = SetTimePrediction(p.leftEnd, window: 15 * 60.0, confidence: p.probability)
    }
    // went with using an extrat nextFromMarkov over using getDeparture anymore
    // this whole allNext loop struction should be consolidated with getNext 
    
//    // Because it's known, we can get a prediction for the end of the next state bounds
//    let nextStateBoundsEndPrediction = getDeparture(fromKnownStateId: prediction.rightId,
//                                                    withEnd: prediction.arrival.date,
//                                                    withDuration: 0.0
//    )

    // Make the next state bounds
    let nextStateBounds: SetBounds = .future(start: prediction.arrival,
                                             end: nextBounds)

    // Finally, make the next state
    return .place(place: nextPlace,
                  bounds: nextStateBounds,
                  confidence: fromState.confidence * prediction.probability)
  }

}
