import Foundation
import UIKit

internal struct BatteryState {
  let id: String
  let value: (UIDeviceBatteryState, Float)
  let timestamp: Date

  init(id: String = UUID().uuidString, _ value: (UIDeviceBatteryState, Float), timestamp: Date = now) {
    self.id = id
    self.value = value
    self.timestamp = timestamp
  }
}

internal protocol BatteryStateProvider: Updatable {
  var state: Variable<BatteryState?> { get }
  var updates: Observable<BatteryState> { get }
}
