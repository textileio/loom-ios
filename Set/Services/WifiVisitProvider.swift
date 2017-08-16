import CoreLocation
import RxSwift

struct WifiRecord {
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

struct WifiVisitsEvent: CustomStringConvertible {
  let action: VisitsAction
  let bssid: String
  let ssid: String

  var primaryTimestamp: Date {
    switch action {
    case .arrive(let time):
      return time
    case .depart(_, let departureTime):
      return departureTime
    }
  }

  var description: String {
    return "\(String(describing: action)), ssid: \(ssid) bssid: \(bssid)"
  }

  var eventType: String {
    switch action {
    case .arrive:
      return "arrival"
    case .depart:
      return "departure"
    }
  }

  init(action: VisitsAction, bssid: String, ssid: String) {
    self.action = action
    self.bssid = bssid
    self.ssid = ssid
  }
}

protocol WifiVisitsProvider: Updatable {
  var wifiVisitEvents: Observable<WifiVisitsEvent> { get }
  var arrivalWifiRecord: Variable<WifiRecord?> { get set }
  var latestWifiRecord: Variable<WifiRecord?> { get set }
  var detectedPairs: Variable<(WifiRecord, WifiRecord)?> { get set }
  func start()
  func stop()
  func update()
}

protocol WifiVisitsSimulation: WifiVisitsProvider {
  func resetData()
  func simulate() -> Bool
}

