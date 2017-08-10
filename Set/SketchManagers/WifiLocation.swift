import Foundation

final class WifiLocation: Sketchable {
  /// String identifier
  var id:            String
  var recordDate:    Date
  let bssid:         String
  let ssid:          String
  var association:   String?

  /// For Hashable
  var hashValue: Int {
    return id.hashValue
  }

//  internal convenience init(record: WifiRecord, association: String?) {
//    self.init(id: record.id, bssid: record.bssid, ssid: record.ssid, recordDate: record.recordDate, association: association)
//  }

  init(id: String, bssid: String, ssid: String, recordDate: Date, association: String?) {
    self.id = id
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
