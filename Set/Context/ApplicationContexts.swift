import Foundation
import UIKit

internal final class ForegroundContext: ContextProducer {
  typealias T = UIApplicationState
  let state: Variable<ContextState?> = Variable(nil)
  let name: String = "foreground"

  func reduce(input: (UIApplicationState, Feature)) -> Bool {
    return input.0 == .active
  }
}

internal final class BackgroundContext: ContextProducer {
  typealias T = UIApplicationState
  let state: Variable<ContextState?> = Variable(nil)
  let name: String = "background"

  func reduce(input: (UIApplicationState, Feature)) -> Bool {
    return input.0 == .background
  }
}
