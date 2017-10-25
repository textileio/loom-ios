import Foundation

internal final class WifiVisits: NSObject {

  private(set) var records: (latest: WifiRecord, arrival: WifiRecord)?
  private(set) var detectedPair: (WifiRecord, WifiRecord)?

  init(records: (WifiRecord, WifiRecord)? = nil) {
    super.init()
    self.records = records
  }

  func update(withRecord record: WifiRecord?) -> WifiVisitEvent? {
    detectedPair = nil
    guard let record = record else {
      // No record, depart
      return depart()
    }
    guard let records = records else {
      // First record, we can arrive
      return arrive(withRecord: record)
    }
    guard records.latest.bssid != record.bssid else {
      // Nothing changed, update latest
      self.records = (record, records.arrival)
      return nil
    }

    // See if we are flipping between two access points of same wifi
    if equal(records.latest.ssid, record.ssid) &&
       record.recordDate.timeIntervalSince(records.latest.recordDate) < 1200 {
      // alert everyone downstream that a potential pair exists at the same location
      detectedPair = (records.latest, record)
    }

    // We're at a different place than last cycle
    return arrive(withRecord: record)
  }

  private func arrive(withRecord record: WifiRecord) -> WifiVisitEvent {
    records = (
      record,
      WifiRecord(bssid: record.bssid,
                 ssid: record.ssid,
                 recordDate: record.recordDate,
                 persistanceKey: "wifi_record_arrival")
    )
    return WifiVisitEvent(action: .arrive(time: record.recordDate),
                          bssid: record.bssid,
                          ssid: record.ssid)
  }

  private func depart() -> WifiVisitEvent? {
    guard let records = records else {
      return nil
    }
    self.records = nil
    return WifiVisitEvent(action: .depart(arrivalTime: records.arrival.recordDate,
                                          departureTime: records.latest.recordDate),
                          bssid: records.arrival.bssid,
                          ssid: records.arrival.ssid)
  }

  private func sanitize(_ ssid: String) -> String {
    var clean = ssid.lowercased()
    for omit in [" ", "-", "_", "5g", "2.4g", "2.4", "5"] {
      clean = clean.replacingOccurrences(of: omit, with: "")
    }
    return clean
  }

  private func equal(_ ssid1: String, _ ssid2: String) -> Bool {
    return sanitize(ssid1) == sanitize(ssid2)
  }
}
