import Foundation
import RxSwift

internal final class ForegroundContext: ContextProducer {
  typealias E = ContextState
  typealias T = UIApplicationState

  let state: Variable<ContextState?> = Variable(nil)

  let name: String = "foreground"

  func reduce(input: (UIApplicationState, Feature)) -> Bool {
    print("foreground context updated")
    guard case .active = input.0 else { return false }
    return true
  }
}

internal final class BackgroundContext: ContextProducer {
  typealias E = ContextState
  typealias T = UIApplicationState

  let state: Variable<ContextState?> = Variable(nil)

  let name: String = "background"

  func reduce(input: (UIApplicationState, Feature)) -> Bool {
    print("background context updated")
    guard case .active = input.0 else { return true }
    return false
  }
}

internal final class PluggedInContext: ContextProducer {
  typealias E = ContextState
  typealias T = UIDeviceBatteryState

  let state: Variable<ContextState?> = Variable(nil)

  let name: String = "pluggedIn"

  func reduce(input: (UIDeviceBatteryState, Feature)) -> Bool {
    print("plugged in context updated")
    switch input.0 {
    case .charging, .full:
      return true
    default:
      return false
    }
  }
}

internal final class OnWifiContext: ContextProducer {
  typealias E = ContextState
  typealias T = WifiLocationState.WifiState

  let state: Variable<ContextState?> = Variable(nil)

  let name: String = "onWifi"

  func reduce(input: (WifiLocationState.WifiState, Feature)) -> Bool {
    print("on wifi context updated")
    switch input.0 {
    case .place:
      return true
    default:
      return false
    }
  }
}
