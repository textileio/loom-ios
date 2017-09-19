import Foundation
import RxSwift

internal final class AtPlaceContext: ContextProducer {
  typealias E = PlaceContextState
  typealias T = PlaceTimeNormality

  let state: Variable<PlaceContextState?> = Variable(nil)

  let name: String = "atPace"

  func reduce(input: (PlaceTimeNormality, Feature)) -> Bool {
    return true
  }
}

internal final class AtPlaceEarlyContext: ContextProducer {
  typealias E = PlaceContextState
  typealias T = PlaceTimeNormality

  let state: Variable<PlaceContextState?> = Variable(nil)

  let name: String = "atPlaceEarly"

  func reduce(input: (PlaceTimeNormality, Feature)) -> Bool {
    guard case .early = input.0 else { return false }
    return true
  }
}

internal final class AtPlaceNormalTimeContext: ContextProducer {
  typealias E = PlaceContextState
  typealias T = PlaceTimeNormality

  let state: Variable<PlaceContextState?> = Variable(nil)

  let name: String = "atPlaceNormalTime"

  func reduce(input: (PlaceTimeNormality, Feature)) -> Bool {
    guard case .normal = input.0 else { return false }
    return true
  }
}

internal final class AtPlaceLateContext: ContextProducer {
  typealias E = PlaceContextState
  typealias T = PlaceTimeNormality

  let state: Variable<PlaceContextState?> = Variable(nil)

  let name: String = "atPlaceLate"

  func reduce(input: (PlaceTimeNormality, Feature)) -> Bool {
    guard case .late = input.0 else { return false }
    return true
  }
}

internal final class AtPlaceNormalDurationContext: ContextProducer {
  typealias E = PlaceContextState
  typealias T = PlaceDurationNormality

  let state: Variable<PlaceContextState?> = Variable(nil)

  let name: String = "atPlaceNormalDuration"

  func reduce(input: (PlaceDurationNormality, Feature)) -> Bool {
    guard case .normal = input.0 else { return false }
    return true
  }
}

internal final class AtPlaceLongerContext: ContextProducer {
  typealias E = PlaceContextState
  typealias T = PlaceDurationNormality

  let state: Variable<PlaceContextState?> = Variable(nil)

  let name: String = "atPlaceLonger"

  func reduce(input: (PlaceDurationNormality, Feature)) -> Bool {
    guard case .long = input.0 else { return false }
    return true
  }
}

internal final class AtPlaceRarelyContext: ContextProducer {
  typealias E = PlaceContextState
  typealias T = PlaceFrequencyNormality

  let state: Variable<PlaceContextState?> = Variable(nil)

  let name: String = "atPlaceRarely"

  func reduce(input: (PlaceFrequencyNormality, Feature)) -> Bool {
    guard case .rare = input.0 else { return false }
    return true
  }
}

internal final class AtPlaceSometimesContext: ContextProducer {
  typealias E = PlaceContextState
  typealias T = PlaceFrequencyNormality

  let state: Variable<PlaceContextState?> = Variable(nil)

  let name: String = "atPlaceSometimes"

  func reduce(input: (PlaceFrequencyNormality, Feature)) -> Bool {
    guard case .some = input.0 else { return false }
    return true
  }
}

internal final class AtPlaceOftenContext: ContextProducer {
  typealias E = PlaceContextState
  typealias T = PlaceFrequencyNormality

  let state: Variable<PlaceContextState?> = Variable(nil)

  let name: String = "atPlaceOften"

  func reduce(input: (PlaceFrequencyNormality, Feature)) -> Bool {
    guard case .often = input.0 else { return false }
    return true
  }
}
