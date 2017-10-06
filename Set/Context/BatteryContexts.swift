import Foundation
import UIKit

internal final class PluggedInContext: ContextProducer {
  typealias T = UIDeviceBatteryState
  let state: Variable<ContextState?> = Variable(nil)
  let name: String = "pluggedIn"

  func reduce(input: (UIDeviceBatteryState, Feature)) -> Bool {
    switch input.0 {
    case .charging, .full:
      return true
    default:
      return false
    }
  }
}
