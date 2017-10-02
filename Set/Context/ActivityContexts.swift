import Foundation
import RxSwift

internal final class StationaryContext: ContextProducer {
  typealias E = ContextState
  typealias T = ActivityType

  let state: Variable<ContextState?> = Variable(nil)

  let name: String = "stationary"

  func reduce(input: (ActivityType, Feature)) -> Bool {
    print("updating stationary context")
    guard case .stationary = input.0 else { return false }
    return true
  }
}

internal final class MovingContext: ContextProducer {
  typealias E = ContextState
  typealias T = ActivityType

  let state: Variable<ContextState?> = Variable(nil)

  let name: String = "moving"

  func reduce(input: (ActivityType, Feature)) -> Bool {
    guard case .stationary = input.0 else { return true }
    return false
  }
}

internal final class WalkingContext: ContextProducer {
  typealias E = ContextState
  typealias T = ActivityType

  let state: Variable<ContextState?> = Variable(nil)

  let name: String = "walking"

  func reduce(input: (ActivityType, Feature)) -> Bool {
    guard case .walking = input.0 else { return false }
    return true
  }
}

internal final class RunningContext: ContextProducer {
  typealias E = ContextState
  typealias T = ActivityType

  let state: Variable<ContextState?> = Variable(nil)

  let name: String = "running"

  func reduce(input: (ActivityType, Feature)) -> Bool {
    guard case .running = input.0 else { return false }
    return true
  }
}

internal final class AutomotiveContext: ContextProducer {
  typealias E = ContextState
  typealias T = ActivityType

  let state: Variable<ContextState?> = Variable(nil)

  let name: String = "automotive"

  func reduce(input: (ActivityType, Feature)) -> Bool {
    guard case .automotive = input.0 else { return false }
    return true
  }
}

internal final class CyclingContext: ContextProducer {
  typealias E = ContextState
  typealias T = ActivityType

  let state: Variable<ContextState?> = Variable(nil)

  let name: String = "cycling"

  func reduce(input: (ActivityType, Feature)) -> Bool {
    guard case .cycling = input.0 else { return false }
    return true
  }
}
