import Foundation

internal struct WifiRecord: Codable {
  let bssid: String
  let ssid: String
  let timestamp: Date

  init(bssid: String, ssid: String, timestamp: Date) {
    self.bssid = bssid
    self.ssid = ssid
    self.timestamp = timestamp
  }
}

extension WifiRecord {

  init?(json: [String: Any]?) {
    guard let json = json,
          let timestamp = Date.fromJSON(value: json["timestamp"]),
          let bssid = json["bssid"] as? String,
          let ssid = json["ssid"] as? String else {
      return nil
    }
    self.timestamp = timestamp
    self.bssid = bssid
    self.ssid = ssid
  }
}
