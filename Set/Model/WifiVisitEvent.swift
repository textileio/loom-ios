import CoreLocation

internal struct WifiRecord {
  let bssid: String
  let ssid: String
  let recordDate: Date

  init(bssid: String, ssid: String, recordDate: Date) {
    self.bssid = bssid
    self.ssid = ssid
    self.recordDate = recordDate
  }
}

internal struct WifiRecords {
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
