import Foundation

final class WifiLocation: Sketchable {
  /// String identifier
  var recordDate:    Date
  let bssid:         String
  let ssid:          String
  var clusterId:     String?
  var coordinates:   [Double]?

  let id: String 

  /// For Hashable
  var hashValue: Int {
    return id.hashValue
  }

  init(bssid: String, ssid: String, recordDate: Date, clusterId: String?, id: String? = nil, coordinates: [Double]? = nil) {
    self.id = id ?? clusterId ?? "wifi+" + bssid // id ?? UUID().uuidString
    self.bssid = bssid
    self.ssid = ssid
    self.recordDate = recordDate
    self.clusterId = clusterId
    self.coordinates = coordinates // simplicity for syncing with the valuable information inside
  }

}

// MARK: Hashable
func == (lhs: WifiLocation, rhs: WifiLocation) -> Bool {
  return lhs.id == rhs.id }
func != (lhs: WifiLocation, rhs: WifiLocation) -> Bool {
  return !(lhs.id == rhs.id)
}
