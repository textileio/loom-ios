import CoreLocation
import RxSwift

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
  let action: VisitsAction
  let bssid: String
  let ssid: String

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
}

internal protocol WifiVisitsSimulation: WifiVisitsProvider {
  func resetData()
  func simulate() -> Bool
}

