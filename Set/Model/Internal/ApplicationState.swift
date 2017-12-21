import UIKit

internal struct ApplicationState: Codable {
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
          let timestamp = Date.fromJSON(value: json["timestamp"]),
          let rawValue = json["value"] as? Int,
          let value = UIApplicationState(rawValue: rawValue) else {
      return nil
    }
    self.timestamp = timestamp
    self.value = value
  }
}
