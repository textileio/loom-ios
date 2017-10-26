import Foundation

internal final class ArrivalContext: ContextProducer {
  typealias T = PlaceNormalityFeature.Value
  let state: Variable<PlaceContextState?> = Variable(nil)
  let name: String = "arrival"

  func reduce(input: (PlaceNormalityFeature.Value, Feature)) -> Bool {
    return true
  }
}

internal final class EarlyArrivalContext: ContextProducer {
  typealias T = PlaceNormalityFeature.Value
  let state: Variable<PlaceContextState?> = Variable(nil)
  let name: String = "earlyArrival"

  func reduce(input: (PlaceNormalityFeature.Value, Feature)) -> Bool {
    guard case .early = input.0 else { return false }
    return true
  }
}

internal final class NormalArrivalContext: ContextProducer {
  typealias T = PlaceNormalityFeature.Value
  let state: Variable<PlaceContextState?> = Variable(nil)
  let name: String = "normalArrival"

  func reduce(input: (PlaceNormalityFeature.Value, Feature)) -> Bool {
    guard case .normal = input.0 else { return false }
    return true
  }
}

internal final class LateArrivalContext: ContextProducer {
  typealias T = PlaceNormalityFeature.Value
  let state: Variable<PlaceContextState?> = Variable(nil)
  let name: String = "lateArrival"

  func reduce(input: (PlaceNormalityFeature.Value, Feature)) -> Bool {
    guard case .late = input.0 else { return false }
    return true
  }
}

internal final class PredictedArrivalContext: ContextProducer {
  typealias T = CurrentCycleFeature.Value
  let state: Variable<CycleContextState?> = Variable(nil)
  let name: String = "predictedArrival"

  func reduce(input: (CurrentCycleFeature.Value, Feature)) -> Bool {
    return true
  }
}
