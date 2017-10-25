import CoreLocation

internal struct WifiRecord {
  let id: String
  let bssid: String
  let ssid: String
  let recordDate: Date
  var key: String

  init(id: String = UUID().uuidString, bssid: String, ssid: String, recordDate: Date, persistanceKey: String = "wifi_record_latest") {
    self.id = id
    self.bssid = bssid
    self.ssid = ssid
    self.recordDate = recordDate
    self.key = persistanceKey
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

extension WifiVisitEvent {

  init?(json: [String: Any]?) {
    guard let json = json,
          let id = json["id"] as? String,
          let timestamp = json["timestamp"] as? Int,
          let data = json["data"] as? [String: Any] else {
      return nil
    }
//    self.id = id
    guard let bssid = data["bssid"] as? String,
          let ssid = data["ssid"] as? String,
          let event = data["event"] as? String else {
      return nil
    }
    let action: VisitAction
    switch event {
    case VisitAction.arriveValue:
      action = .arrive(time: Date(millisecondsSince1970: timestamp))
    case VisitAction.departValue:
      let secondaryTimestamp = (data["secondaryTimestamp"] as? Int).flatMap {
        Date(millisecondsSince1970: $0)
      }
      action = .depart(arrivalTime: secondaryTimestamp, departureTime: Date(millisecondsSince1970: timestamp))
    default:
      return nil
    }
    self.action = action
    self.bssid = bssid
    self.ssid = ssid
  }
}
