import Foundation

internal final class ForegroundContext: ContextProducer {
  typealias T = ApplicationState
  let state: Variable<ContextState?> = Variable(nil)
  let name: String = "foreground"

  func reduce(input: (ApplicationState, Feature)) -> Bool {
    return input.0.value == .active
  }
}

internal final class BackgroundContext: ContextProducer {
  typealias T = ApplicationState
  let state: Variable<ContextState?> = Variable(nil)
  let name: String = "background"

  func reduce(input: (ApplicationState, Feature)) -> Bool {
    return input.0.value == .background
  }
}
