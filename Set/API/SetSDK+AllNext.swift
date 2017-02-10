import Foundation
import CoreLocation

public extension SetSDK {

  public func getAllNext() -> (states: [SetState], timestamp: Date) {
    return getAllNext(fromState: getNow().state)
  }

  public func getAllNext(withDepth depth: Int) -> (states: [[SetState]], timestamp: Date) {
    guard 1...5 ~= depth else {
      fatalError("getAllNext(withDepth:) depth must be between 1 and 5.")
    }

    var allNextStates: [[SetState]] = getAllNext().states.map { [$0] }
    for i in 0...allNextStates.count {
      for j in 1...depth-1 {
        allNextStates[i].append(getNext(fromState: allNextStates[i][j-1]).state)
      }
    }

    return (allNextStates, Date())
  }

  internal func getAllNext(fromState: SetState) -> (states: [SetState], timestamp: Date) {
    guard case .unknown = fromState else {
      return ([.unknown], Date())
    }
    guard case .unknown = fromState.bounds else {
      return ([.unknown], Date())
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
