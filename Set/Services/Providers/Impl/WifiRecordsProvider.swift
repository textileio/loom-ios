import Foundation
import SystemConfiguration.CaptiveNetwork

internal final class WifiRecordsProvider: Provider {
  typealias T = WifiRecord

  func getLatest(completion: @escaping (WifiRecord?) -> Void) {
    guard let interfaces: NSArray = CNCopySupportedInterfaces(),
          interfaces.count > 0 else {
      completion(nil)
      return
    }
    let interface = interfaces[0]
    guard let interfaceInfo = CNCopyCurrentNetworkInfo(interface as! CFString) as NSDictionary?,
          let ssid = interfaceInfo[kCNNetworkInfoKeySSID as String] as? String,
          let bssid = interfaceInfo[kCNNetworkInfoKeyBSSID as String] as? String else {
      completion(nil)
      return
    }
    completion(WifiRecord(bssid: bssid, ssid: ssid, timestamp: now))
  }
}
