import Foundation
import RxSwift
import SystemConfiguration.CaptiveNetwork

class ProductionWifiRecordProvider: WifiRecordProvider {

  lazy private(set) var updates: Observable<[WifiRecord]> = self.updatesSubject.asObservable()

  private let updatesSubject = PublishSubject<[WifiRecord]>()

  private let wifiManager:NSArray = CNCopySupportedInterfaces()
  private var wifiRecords: [WifiRecord]

  init(wifiRecords: [WifiRecord]) {
    self.wifiRecords = wifiRecords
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
      guard let startIndex: Int = self.wifiRecords.index(where: { record in
        record.startDate >= start
      }) else {
        handler([])
        return
      }
      let endIndex: Int = self.wifiRecords.index(where: { record in
        record.startDate > end
      }) ?? self.wifiRecords.count - 1
      handler(self.wifiRecords[startIndex...endIndex])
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
      self.wifiRecords.append(contentsOf: wifiRecord)
      break
    }
    completion?()
    return
  }

  private func purge() {
    guard let index: Int = wifiRecords.index(where: { record in
      record.startDate >= Date().addingTimeInterval(keepInterval)
    }) else {
      return
    }
    wifiRecords.removeSubrange(0..<index)
  }
}

