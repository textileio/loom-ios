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

internal final class PredictedArrivalFromHomeContext: ContextProducer {
  typealias T = CurrentCyclesFeature.Value
  let state: Variable<CycleContextState?> = Variable(nil)
  let name: String = "predictedArrivalFromHome"

  func reduce(input: (CurrentCyclesFeature.Value, Feature)) -> Bool {
    return input.0.homeCycle != nil
  }

  func produce(input: (CurrentCyclesFeature.Value, Feature)) -> CycleContextState? {
    guard reduce(input: input) else {
      return nil
    }
    let cycle = input.0.homeCycle!

    return CycleContextState(name: name,
                             bounds: .current(start: cycle.start - cycle.timeDelta, end: nil),
                             confidence: cycle.likelihood,
                             places: cycle.places,
                             offsets: cycle.offsets)
  }
}

internal final class PredictedArrivalFromWorkContext: ContextProducer {
  typealias T = CurrentCyclesFeature.Value
  let state: Variable<CycleContextState?> = Variable(nil)
  let name: String = "predictedArrivalFromWork"

  func reduce(input: (CurrentCyclesFeature.Value, Feature)) -> Bool {
    return input.0.workCycle != nil
  }

  func produce(input: (CurrentCyclesFeature.Value, Feature)) -> CycleContextState? {
    guard reduce(input: input) else {
      return nil
    }
    let cycle = input.0.workCycle!

    return CycleContextState(name: name,
                             bounds: .current(start: cycle.start - cycle.timeDelta, end: nil),
                             confidence: cycle.likelihood,
                             places: cycle.places,
                             offsets: cycle.offsets)
  }
}
