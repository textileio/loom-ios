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
    return input.0 != .active
  }
}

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

internal final class OnWifiContext: ContextProducer {
  typealias T = WifiLocationState.WifiState
  let state: Variable<ContextState?> = Variable(nil)
  let name: String = "onWifi"

  func reduce(input: (WifiLocationState.WifiState, Feature)) -> Bool {
    switch input.0 {
    case .place:
      return true
    default:
      return false
    }
  }
}
