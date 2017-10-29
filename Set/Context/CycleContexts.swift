import Foundation

internal final class CycleContext: ContextProducer {
  typealias T = CurrentCycle
  let state: Variable<CycleContextState?> = Variable(nil)
  let name: String

  init(name: String) {
    self.name = name
  }

  func reduce(input: (CurrentCycle, Feature)) -> Bool {
    return true
  }
}
