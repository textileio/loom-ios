import Foundation
import RxSwift

internal final class WeekendContext: ContextProducer {
  typealias E = ContextState
  typealias T = Bool

  let state: Variable<ContextState?> = Variable(nil)

  let name: String = "weekend"

  func reduce(input: (Bool, Feature)) -> Bool {
    return input.0
  }
}

internal final class MorningContext: ContextProducer {
  typealias E = ContextState
  typealias T = PartOfDay

  let state: Variable<ContextState?> = Variable(nil)

  let name: String = PartOfDay.morning.description

  func reduce(input: (PartOfDay, Feature)) -> Bool {
    guard case .morning = input.0 else { return false }
    return true
  }
}

internal final class AfternoonContext: ContextProducer {
  typealias E = ContextState
  typealias T = PartOfDay

  let state: Variable<ContextState?> = Variable(nil)

  let name: String = PartOfDay.afternoon.description

  func reduce(input: (PartOfDay, Feature)) -> Bool {
    guard case .afternoon = input.0 else { return false }
    return true
  }
}

internal final class EveningContext: ContextProducer {
  typealias E = ContextState
  typealias T = PartOfDay

  let state: Variable<ContextState?> = Variable(nil)

  let name: String = PartOfDay.evening.description

  func reduce(input: (PartOfDay, Feature)) -> Bool {
    guard case .evening = input.0 else { return false }
    return true
  }
}

internal final class NightContext: ContextProducer {
  typealias E = ContextState
  typealias T = PartOfDay

  let state: Variable<ContextState?> = Variable(nil)

  let name: String = PartOfDay.night.description

  func reduce(input: (PartOfDay, Feature)) -> Bool {
    guard case .night = input.0 else { return false }
    return true
  }
}
