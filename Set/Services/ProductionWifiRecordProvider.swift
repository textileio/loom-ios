import Foundation
import RxSwift
import SystemConfiguration.CaptiveNetwork

class ProductionWifiRecordProvider: WifiRecordProvider {

  lazy private(set) var updates: Observable<[WifiRecord]> = self.updatesSubject.asObservable()

  private let updatesSubject = PublishSubject<[WifiRecord]>()

  private let wifiManager:NSArray = CNCopySupportedInterfaces()
  private var WifiRecords: [WifiRecord]

  init(WifiRecords: [WifiRecord]) {
    self.WifiRecords = WifiRecords
  }

  func update() {
    query()
  }

  func queryActivityStarting(from start: Date, to end: Date, withHandler handler: @escaping (ArraySlice<WifiRecord>) -> Void) {
    guard start < end else {
      handler([])
      return
    }
    query { [unowned self] in
      guard let startIndex: Int = self.WifiRecords.index(where: { record in
        record.startDate >= start
      }) else {
        handler([])
        return
      }
      let endIndex: Int = self.WifiRecords.index(where: { record in
        record.startDate > end
      }) ?? self.WifiRecords.count - 1
      handler(self.WifiRecords[startIndex...endIndex])
    }
  }

  private func query(completion: (() -> Void)? = nil) {
    guard let interfaces = wifiManager else { return }
    for interface in interfaces {
      guard
        let interfaceInfo = CNCopyCurrentNetworkInfo(interface as! CFString) as NSDictionary?,
        let ssid = interfaceInfo[kCNNetworkInfoKeySSID as String] as? String,
        let bssid = interfaceInfo[kCNNetworkInfoKeyBSSID as String] as? String
        else { continue }
      
      let wifiRecord = WifiRecord(bssid: bssid, ssid: ssid, startDate: Date())
      self.updatesSubject.onNext(wifiRecord)
      self.WifiRecords.append(contentsOf: wifiRecord)
      break
    }
    completion?()
    return
  }
}

