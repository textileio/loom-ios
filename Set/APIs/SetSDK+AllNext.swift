import Foundation
import CoreLocation

public extension SetSDK {

  internal func getAllNext(fromState: SetState) -> (states: [SetState], timestamp: Date) {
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

//    if predictions.count > 0 {
      for prediction in predictions {
        nextStates.append(getNext(fromState: fromState, withPrediction: prediction))
      }
      return (nextStates, Date())
//    }

    // We don't have any prior knowledge about this from state
    // So, we'll use FromUnkown to estimate next arrive at a known state
//    return ([getNext(fromState: fromState,
//                     withPrediction: nextFromUnknown(leftId: fromState.id,
//                                                     time: fromState.bounds.rawBounds.end))], Date())
  }

  internal func getAllNext(withDepth depth: SetNextDepth) -> (states: [[SetState]], timestamp: Date) {
    return getAllNext(fromState: getNow().state, withDepth: depth)
  }

  internal func getAllNext(fromState: SetState, withDepth depth: SetNextDepth) -> (states: [[SetState]], timestamp: Date) {
    var allNextStates: [[SetState]] = getAllNext(fromState: fromState).states.map { [$0] }
    for i in 0..<allNextStates.count {
      for j in 1...depth.rawValue-1 {
        allNextStates[i].append(getNext(fromState: allNextStates[i][j-1]).state)
      }
    }
    return (allNextStates, Date())
  }
  
}
