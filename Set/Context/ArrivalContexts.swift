import Foundation
import RxSwift

internal final class ArrivalContext: ContextProducer {
  typealias E = PlaceContextState
  typealias T = PlaceTimeNormality

  let state: Variable<PlaceContextState?> = Variable(nil)

  let name: String = "arrival"

  func reduce(input: (PlaceTimeNormality, Feature)) -> Bool {
    return true
  }
}

internal final class EarlyArrivalContext: ContextProducer {
  typealias E = PlaceContextState
  typealias T = PlaceTimeNormality

  let state: Variable<PlaceContextState?> = Variable(nil)

  let name: String = "earlyArrival"

  func reduce(input: (PlaceTimeNormality, Feature)) -> Bool {
    guard case .early = input.0 else { return false }
    return true
  }
}

internal final class NormalArrivalContext: ContextProducer {
  typealias E = PlaceContextState
  typealias T = PlaceTimeNormality

  let state: Variable<PlaceContextState?> = Variable(nil)

  let name: String = "normalArrival"

  func reduce(input: (PlaceTimeNormality, Feature)) -> Bool {
    guard case .normal = input.0 else { return false }
    return true
  }
}

internal final class LateArrivalContext: ContextProducer {
  typealias E = PlaceContextState
  typealias T = PlaceTimeNormality

  let state: Variable<PlaceContextState?> = Variable(nil)

  let name: String = "lateArrival"

  func reduce(input: (PlaceTimeNormality, Feature)) -> Bool {
    guard case .late = input.0 else { return false }
    return true
  }
}