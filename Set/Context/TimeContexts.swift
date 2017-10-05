import Foundation

internal final class WeekendContext: ContextProducer {
  typealias T = Bool
  let state: Variable<ContextState?> = Variable(nil)
  let name: String = "weekend"

  func reduce(input: (Bool, Feature)) -> Bool {
    return input.0
  }
}

internal final class MorningContext: ContextProducer {
  typealias T = PartOfDayFeature.Value
  let state: Variable<ContextState?> = Variable(nil)
  let name: String = PartOfDayFeature.Value.morning.description

  func reduce(input: (PartOfDayFeature.Value, Feature)) -> Bool {
    return input.0 == .morning
  }
}

internal final class AfternoonContext: ContextProducer {
  typealias T = PartOfDayFeature.Value
  let state: Variable<ContextState?> = Variable(nil)
  let name: String = PartOfDayFeature.Value.afternoon.description

  func reduce(input: (PartOfDayFeature.Value, Feature)) -> Bool {
    return input.0 == .afternoon
  }
}

internal final class EveningContext: ContextProducer {
  typealias T = PartOfDayFeature.Value
  let state: Variable<ContextState?> = Variable(nil)
  let name: String = PartOfDayFeature.Value.evening.description

  func reduce(input: (PartOfDayFeature.Value, Feature)) -> Bool {
    return input.0 == .evening
  }
}

internal final class NightContext: ContextProducer {
  typealias T = PartOfDayFeature.Value
  let state: Variable<ContextState?> = Variable(nil)
  let name: String = PartOfDayFeature.Value.night.description

  func reduce(input: (PartOfDayFeature.Value, Feature)) -> Bool {
    return input.0 == .night
  }
}
