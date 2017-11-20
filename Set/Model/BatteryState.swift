import UIKit

internal struct BatteryState {
  let value: (UIDeviceBatteryState, Float)
  let timestamp: Date

  init(_ value: (UIDeviceBatteryState, Float), timestamp: Date = now) {
    self.value = value
    self.timestamp = timestamp
  }
}

extension BatteryState {

  init?(json: [String: Any]?) {
    guard let json = json,
          let timestamp = json["timestamp"] as? Int,
          let rawValue = json["value1"] as? Int,
          let value1 = UIDeviceBatteryState(rawValue: rawValue),
          let value2 = json["value2"] as? Float else {
      return nil
    }
    self.timestamp = Date(millisecondsSince1970: timestamp)
    self.value = (value1, value2)
  }
}
