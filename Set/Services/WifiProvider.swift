import Foundation
import RxSwift

struct WifiRecord {
  let id:         String
  let bssid:      String
  let ssid:       String
  let startDate:  Date

  init(id: String = UUID().uuidString, bssid: String, ssid: String, startDate: Date) {
    self.id         = id
    self.bssid      = bssid
    self.ssid       = ssid
    self.startDate  = startDate
  }
}

protocol WifiRecordProvider {
  var updates: Observable<[WifiRecord]> { get }
  func update()
  func queryWifiStarting(from start: Date, to end: Date, withHandler handler: @escaping (ArraySlice<WifiRecord>) -> Void)
}

