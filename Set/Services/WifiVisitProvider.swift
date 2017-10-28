import CoreLocation

internal struct WifiRecord {
  var key:        String
  let bssid:      String
  let ssid:       String
  let recordDate:  Date

  init(bssid: String, ssid: String, recordDate: Date, persistanceKey: String = "wifi_record_latest") {
    self.key          = persistanceKey
    self.bssid        = bssid
    self.ssid         = ssid
    self.recordDate   = recordDate
  }
}

internal struct WifiVisitsEvent: CustomStringConvertible {
  let id: String
  let action: VisitsAction
  let bssid: String
  let ssid: String

  init(id: String = UUID().uuidString, action: VisitsAction, bssid: String, ssid: String) {
    self.id = id
    self.action = action
    self.bssid = bssid
    self.ssid = ssid
  }

  init?(json: [String: Any]?) {
    guard let json = json,
          let id = json["id"] as? String,
          let timestamp = json["timestamp"] as? Int,
          let data = json["data"] as? [String: Any] else {
      return nil
    }
    self.id = id
    guard let bssid = data["bssid"] as? String,
          let ssid = data["ssid"] as? String,
          let event = data["event"] as? String else {
      return nil
    }
    let action: VisitsAction
    switch event {
    case VisitsAction.arriveValue:
      action = .arrive(time: Date(millisecondsSince1970: timestamp))
    case VisitsAction.departValue:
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

  var description: String {
    return "\(String(describing: action)), ssid: \(ssid) bssid: \(bssid)"
  }
}

internal protocol WifiVisitsProvider: Updatable {
  var wifiVisitEvents: Observable<WifiVisitsEvent> { get }
  var arrivalWifiRecord: Variable<WifiRecord?> { get set }
  var latestWifiRecord: Variable<WifiRecord?> { get set }
  var detectedPairs: Variable<(WifiRecord, WifiRecord)?> { get set }
  func start()
  func stop()
  func update()
  func getCurrentNetwork() -> (bssid: String, ssid: String, info: NSDictionary)?
}

internal protocol WifiVisitsSimulation: WifiVisitsProvider {
  func resetData()
  func simulate() -> Bool
}
