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

internal final class ArrivedAtRarelyContext: ContextProducer {
    typealias T = PlaceRankInboundTransitionsPercentileFeature.Value
    let state: Variable<PlaceContextState?> = Variable(nil)
    let name: String = "arrivedAtRarely"
    
    func reduce(input: (PlaceRankInboundTransitionsPercentileFeature.Value, Feature)) -> Bool {
        guard case .rare = input.0 else { return false }
        return true
    }
}

internal final class ArrivedAtSometimesContext: ContextProducer {
    typealias T = PlaceRankInboundTransitionsPercentileFeature.Value
    let state: Variable<PlaceContextState?> = Variable(nil)
    let name: String = "arrivedAtSometimes"
    
    func reduce(input: (PlaceRankInboundTransitionsPercentileFeature.Value, Feature)) -> Bool {
        guard case .some = input.0 else { return false }
        return true
    }
}

internal final class ArrivedAtOftenContext: ContextProducer {
    typealias T = PlaceRankInboundTransitionsPercentileFeature.Value
    let state: Variable<PlaceContextState?> = Variable(nil)
    let name: String = "arrivedAtOften"
    
    func reduce(input: (PlaceRankInboundTransitionsPercentileFeature.Value, Feature)) -> Bool {
        guard case .often = input.0 else { return false }
        return true
    }
}
