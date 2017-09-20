import Foundation
import RxSwift

internal final class DepartureContext: ContextProducer {
  typealias E = PlaceContextState
  typealias T = TripTimeNormality

  let state: Variable<PlaceContextState?> = Variable(nil)

  let name: String = "departure"

  func reduce(input: (TripTimeNormality, Feature)) -> Bool {
    return true
  }
}

internal final class EarlyDepartureContext: ContextProducer {
  typealias E = PlaceContextState
  typealias T = TripTimeNormality

  let state: Variable<PlaceContextState?> = Variable(nil)

  let name: String = "earlyDeparture"

  func reduce(input: (TripTimeNormality, Feature)) -> Bool {
    guard case .early = input.0 else { return false }
    return true
  }
}

internal final class NormalDepartureContext: ContextProducer {
  typealias E = PlaceContextState
  typealias T = TripTimeNormality

  let state: Variable<PlaceContextState?> = Variable(nil)

  let name: String = "normalDeparture"

  func reduce(input: (TripTimeNormality, Feature)) -> Bool {
    guard case .normal = input.0 else { return false }
    return true
  }
}

internal final class LateDepartureContext: ContextProducer {
  typealias E = PlaceContextState
  typealias T = TripTimeNormality

  let state: Variable<PlaceContextState?> = Variable(nil)

  let name: String = "lateDeparture"

  func reduce(input: (TripTimeNormality, Feature)) -> Bool {
    guard case .late = input.0 else { return false }
    return true
  }
}