import Foundation
import UIKit

internal struct ApplicationState {
  let id: String
  let value: UIApplicationState
  let timestamp: Date

  init(id: String = UUID().uuidString, _ value: UIApplicationState, timestamp: Date = now) {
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
    guard let rawValue = data["value"] as? Int,
          let value = UIApplicationState(rawValue: rawValue) else {
      return nil
    }
    self.value = value
  }
}

internal protocol ApplicationStateProvider: Updatable {
  var state: Variable<ApplicationState?> { get }
  var updates: Observable<ApplicationState> { get }
}
