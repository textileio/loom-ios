import Foundation
import UIKit

internal final class ProductionBatteryStateProvider: BatteryStateProvider {
  let state: Variable<BatteryState?> = Variable(nil)
  lazy private(set) var updates: Observable<BatteryState> = self.state
    .asObservable()
    .filter { $0 != nil }
    .map { $0! }
    .share()

  func update() {
    if !UIDevice.current.isBatteryMonitoringEnabled {
      UIDevice.current.isBatteryMonitoringEnabled = true
    }
    state.value = BatteryState(value: (UIDevice.current.batteryState, UIDevice.current.batteryLevel), timestamp: now)
  }
}
