import Foundation
import UIKit

// TODO: we could have some other charge related context here
// - low power mode (< 20%)
// - fully charged (100%)

internal final class PluggedInContext: ContextProducer {
  typealias T = (UIDeviceBatteryState, Float)
  let state: Variable<ContextState?> = Variable(nil)
  let name: String = "pluggedIn"

  func reduce(input: ((UIDeviceBatteryState, Float), Feature)) -> Bool {
    switch input.0.0 {
    case .charging, .full:
      return true
    default:
      return false
    }
  }
}
