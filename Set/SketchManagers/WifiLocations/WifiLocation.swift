import Foundation

internal final class WifiLocation: Sketchable {
  var id:            String
  var recordDate:    Date
  let bssid:         String
  let ssid:          String
  var clusterId:     String?

  let locationId: String

  var isChild: Bool {
    // Is the wifiLocation a child of another wifilocation
    let components = id.components(separatedBy: "+")
    if let tag = components.first, tag == "wifi", let pid = components.last {
        return pid != bssid
    }
    return false
  }
  /// For Hashable
  var hashValue: Int {
    return locationId.hashValue
  }

  init(bssid: String, ssid: String, recordDate: Date, clusterId: String?, id: String? = nil, locationId: String = UUID().uuidString) {
    self.locationId = locationId // rarely set externally
    self.bssid = bssid
    self.ssid = ssid
    self.recordDate = recordDate
    self.clusterId = clusterId
    self.id = id ?? clusterId ?? "wifi+" + bssid
  }

}

// MARK: Hashable
internal func == (lhs: WifiLocation, rhs: WifiLocation) -> Bool {
  return lhs.locationId == rhs.locationId }
internal func != (lhs: WifiLocation, rhs: WifiLocation) -> Bool {
  return !(lhs.locationId == rhs.locationId)
}
