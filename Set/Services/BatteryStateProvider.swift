import UIKit

internal final class BatteryStateProvider: Provider {
  typealias T = BatteryState

  func getLatest(completion: (BatteryState?) -> Void) {
    if !UIDevice.current.isBatteryMonitoringEnabled {
      UIDevice.current.isBatteryMonitoringEnabled = true
    }
    completion(BatteryState((UIDevice.current.batteryState, UIDevice.current.batteryLevel), timestamp: now))
  }
}
