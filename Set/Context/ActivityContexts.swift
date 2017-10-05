import Foundation

internal final class StationaryContext: ContextProducer {
  typealias T = ActivityType
  let state: Variable<ContextState?> = Variable(nil)
  let name: String = "stationary"

  func reduce(input: (ActivityType, Feature)) -> Bool {
    return input.0 == .stationary
  }
}

internal final class MovingContext: ContextProducer {
  typealias T = ActivityType
  let state: Variable<ContextState?> = Variable(nil)
  let name: String = "moving"

  func reduce(input: (ActivityType, Feature)) -> Bool {
    return input.0 != .stationary
  }
}

internal final class WalkingContext: ContextProducer {
  typealias T = ActivityType
  let state: Variable<ContextState?> = Variable(nil)
  let name: String = "walking"

  func reduce(input: (ActivityType, Feature)) -> Bool {
    return input.0 == .walking
  }
}

internal final class RunningContext: ContextProducer {
  typealias T = ActivityType
  let state: Variable<ContextState?> = Variable(nil)
  let name: String = "running"

  func reduce(input: (ActivityType, Feature)) -> Bool {
    return input.0 == .running
  }
}

internal final class AutomotiveContext: ContextProducer {
  typealias T = ActivityType
  let state: Variable<ContextState?> = Variable(nil)
  let name: String = "automotive"

  func reduce(input: (ActivityType, Feature)) -> Bool {
    return input.0 == .automotive
  }
}

internal final class CyclingContext: ContextProducer {
  typealias T = ActivityType
  let state: Variable<ContextState?> = Variable(nil)
  let name: String = "cycling"

  func reduce(input: (ActivityType, Feature)) -> Bool {
    return input.0 == .cycling
  }
}
