import Foundation
import RxSwift

internal final class DepartureContext: ContextProducer {
  typealias E = PlaceContextState
  typealias T = DepartureNormalityFeature.Value

  let state: Variable<PlaceContextState?> = Variable(nil)

  let name: String = "departure"

  func reduce(input: (DepartureNormalityFeature.Value, Feature)) -> Bool {
    return true
  }
}

internal final class EarlyDepartureContext: ContextProducer {
  typealias E = PlaceContextState
  typealias T = DepartureNormalityFeature.Value

  let state: Variable<PlaceContextState?> = Variable(nil)

  let name: String = "earlyDeparture"

  func reduce(input: (DepartureNormalityFeature.Value, Feature)) -> Bool {
    guard case .early = input.0 else { return false }
    return true
  }
}

internal final class NormalDepartureContext: ContextProducer {
  typealias E = PlaceContextState
  typealias T = DepartureNormalityFeature.Value

  let state: Variable<PlaceContextState?> = Variable(nil)

  let name: String = "normalDeparture"

  func reduce(input: (DepartureNormalityFeature.Value, Feature)) -> Bool {
    guard case .normal = input.0 else { return false }
    return true
  }
}

internal final class LateDepartureContext: ContextProducer {
  typealias E = PlaceContextState
  typealias T = DepartureNormalityFeature.Value

  let state: Variable<PlaceContextState?> = Variable(nil)

  let name: String = "lateDeparture"

  func reduce(input: (DepartureNormalityFeature.Value, Feature)) -> Bool {
    guard case .late = input.0 else { return false }
    return true
  }
}