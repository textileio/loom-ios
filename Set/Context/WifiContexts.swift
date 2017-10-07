import Foundation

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
