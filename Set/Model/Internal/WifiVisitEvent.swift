import CoreLocation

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
          let timestamp = json["timestamp"] as? Int,
          let bssid = json["bssid"] as? String,
          let ssid = json["ssid"] as? String else {
      return nil
    }
    self.timestamp = Date(millisecondsSince1970: timestamp)
    self.bssid = bssid
    self.ssid = ssid
  }
}

internal struct WifiRecords: Codable {
  let latest: WifiRecord
  let arrival: WifiRecord

  init(latest: WifiRecord, arrival: WifiRecord) {
    self.latest = latest
    self.arrival = arrival
  }
}

internal struct WifiVisitEvent: CustomStringConvertible {
  let action: VisitAction
  let bssid: String
  let ssid: String

  init(action: VisitAction, bssid: String, ssid: String) {
    self.action = action
    self.bssid = bssid
    self.ssid = ssid
  }

  var description: String {
    return "\(String(describing: action)), ssid: \(ssid) bssid: \(bssid)"
  }
}
