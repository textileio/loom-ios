import Foundation

internal final class DepartureContext: ContextProducer {
  typealias T = DepartureNormalityFeature.Value
  let state: Variable<PlaceContextState?> = Variable(nil)
  let name: String = "departure"

  func reduce(input: (DepartureNormalityFeature.Value, Feature)) -> Bool {
    return true
  }
}

internal final class EarlyDepartureContext: ContextProducer {
  typealias T = DepartureNormalityFeature.Value
  let state: Variable<PlaceContextState?> = Variable(nil)
  let name: String = "earlyDeparture"

  func reduce(input: (DepartureNormalityFeature.Value, Feature)) -> Bool {
    guard case .early = input.0 else { return false }
    return true
  }
}

internal final class NormalDepartureContext: ContextProducer {
  typealias T = DepartureNormalityFeature.Value
  let state: Variable<PlaceContextState?> = Variable(nil)
  let name: String = "normalDeparture"

  func reduce(input: (DepartureNormalityFeature.Value, Feature)) -> Bool {
    guard case .normal = input.0 else { return false }
    return true
  }
}

internal final class LateDepartureContext: ContextProducer {
  typealias T = DepartureNormalityFeature.Value
  let state: Variable<PlaceContextState?> = Variable(nil)
  let name: String = "lateDeparture"

  func reduce(input: (DepartureNormalityFeature.Value, Feature)) -> Bool {
    guard case .late = input.0 else { return false }
    return true
  }
}

internal final class DepartedFromRarelyContext: ContextProducer {
    typealias T = PlaceRankOutboundTransitionsPercentileFeature.Value
    let state: Variable<PlaceContextState?> = Variable(nil)
    let name: String = "departedFromRarely"
    
    func reduce(input: (PlaceRankOutboundTransitionsPercentileFeature.Value, Feature)) -> Bool {
        guard case .rare = input.0 else { return false }
        return true
    }
}

internal final class DepartedFromSometimesContext: ContextProducer {
    typealias T = PlaceRankOutboundTransitionsPercentileFeature.Value
    let state: Variable<PlaceContextState?> = Variable(nil)
    let name: String = "departedFromSometimes"
    
    func reduce(input: (PlaceRankOutboundTransitionsPercentileFeature.Value, Feature)) -> Bool {
        guard case .some = input.0 else { return false }
        return true
    }
}

internal final class DepartedFromOftenContext: ContextProducer {
    typealias T = PlaceRankOutboundTransitionsPercentileFeature.Value
    let state: Variable<PlaceContextState?> = Variable(nil)
    let name: String = "departedFromOften"
    
    func reduce(input: (PlaceRankOutboundTransitionsPercentileFeature.Value, Feature)) -> Bool {
        guard case .often = input.0 else { return false }
        return true
    }
}
