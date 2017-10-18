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

  init?(json: [String: Any]?) {
    guard let json = json,
          let id = json["id"] as? String,
          let timestamp = json["timestamp"] as? Double,
          let data = json["data"] as? [String: Any] else {
      return nil
    }
    self.id = id
    self.timestamp = Date(millisecondsSince1970: timestamp)
    guard let rawValue = data["value1"] as? Int,
          let value1 = UIDeviceBatteryState(rawValue: rawValue),
          let value2 = data["value2"] as? Float else {
      return nil
    }
    self.value = (value1, value2)
  }
}

internal protocol BatteryStateProvider: Updatable {
  var state: Variable<BatteryState?> { get }
  var updates: Observable<BatteryState> { get }
}
