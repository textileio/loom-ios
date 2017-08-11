import Foundation

final class WifiLocation: Sketchable {
  /// String identifier
  var recordDate:    Date
  let bssid:         String
  let ssid:          String
  var association:   String?

  let id: String 

  /// For Hashable
  var hashValue: Int {
    return id.hashValue
  }

  init(bssid: String, ssid: String, recordDate: Date, association: String?, id: String? = nil) {
    self.id = id ?? association ?? "wifi+" + bssid // id ?? UUID().uuidString
    self.bssid = bssid
    self.ssid = ssid
    self.recordDate = recordDate
    self.association = association
  }
}

// MARK: Hashable
func == (lhs: WifiLocation, rhs: WifiLocation) -> Bool {
  return lhs.id == rhs.id }
func != (lhs: WifiLocation, rhs: WifiLocation) -> Bool {
  return !(lhs.id == rhs.id)
}
