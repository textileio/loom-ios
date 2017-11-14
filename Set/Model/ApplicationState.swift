import UIKit

internal struct ApplicationState {
  let value: UIApplicationState
  let timestamp: Date

  init(_ value: UIApplicationState, timestamp: Date = now) {
    self.value = value
    self.timestamp = timestamp
  }
}

extension ApplicationState {

  init?(json: [String: Any]?) {
    guard let json = json,
          let timestamp = json["timestamp"] as? Int,
          let rawValue = json["value"] as? Int,
          let value = UIApplicationState(rawValue: rawValue) else {
      return nil
    }
    self.timestamp = Date(millisecondsSince1970: timestamp)
    self.value = value
  }
}
