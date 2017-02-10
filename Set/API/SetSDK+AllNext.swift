import Foundation
import CoreLocation

public extension SetSDK {

  public func getAllNext() -> (states: [SetState], timestamp: Date) {
    return getAllNext(fromState: getNow().state)
  }

  public func getAllNext(withDepth depth: SetNextDepth) -> (states: [[SetState]], timestamp: Date) {
    var allNextStates: [[SetState]] = getAllNext().states.map { [$0] }
    for i in 0..<allNextStates.count {
      for j in 1...depth.rawValue-1 {
        allNextStates[i].append(getNext(fromState: allNextStates[i][j-1]).state)
      }
    }

    return (allNextStates, Date())
  }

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

    // Get predictions from our semi-Markov model
    let predictions = Markov(transitions: transitionsSketch, durations: durationsSketch)
      .allNext(leftId: fromState.id, duration: fromState.bounds.duration)

    for prediction in predictions {
      nextStates.append(getNext(fromState: fromState, withPrediction: prediction))
    }

    return (nextStates, Date())
  }

}
