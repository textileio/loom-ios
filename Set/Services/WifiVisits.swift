import CoreLocation
import SystemConfiguration.CaptiveNetwork

internal final class WifiVisits: NSObject, WifiVisitsProvider {

  var arrivalWifiRecord = Variable<WifiRecord?>(nil)
  var latestWifiRecord = Variable<WifiRecord?>(nil)
  var detectedPairs: Variable<(WifiRecord, WifiRecord)?> = Variable(nil)

  lazy private(set) var wifiVisitEvents: Observable<WifiVisitsEvent> = self.eventsVariable
    .asObservable()
    .filter { $0 != nil }
    .map { $0! }
  let eventsVariable = Variable<WifiVisitsEvent?>(nil)

  func start() {
  }

  func stop() {
  }

  func depart() {
    if let arrival = self.arrivalWifiRecord.value, let latest = self.latestWifiRecord.value {
      // Emit departure
      let action: VisitsAction = .depart(arrivalTime: arrival.recordDate, departureTime: latest.recordDate)
      let event = WifiVisitsEvent(
        action: action,
        bssid: arrival.bssid,
        ssid: arrival.ssid
      )
      // Set arrival = nil, latest = nil
      self.arrivalWifiRecord.value = nil
      self.latestWifiRecord.value = nil
      // Event update must come AFTER update of state variables
      self.emit(event: event)
    }
  }

  func arrive(arrival: WifiRecord) {
    // Emit arrival
    let action: VisitsAction = .arrive(time: arrival.recordDate)
    let event = WifiVisitsEvent(
      action: action,
      bssid: arrival.bssid,
      ssid: arrival.ssid
    )
    // Set our arrival value
    let persistableArrival = WifiRecord(bssid: arrival.bssid, ssid: arrival.ssid, recordDate: arrival.recordDate, persistanceKey: "wifi_record_arrival")
    self.latestWifiRecord.value = arrival
    self.arrivalWifiRecord.value = persistableArrival
    // Event update must come AFTER update of state variables
    self.emit(event: event)
  }

  func emit(event: WifiVisitsEvent) {
    eventsVariable.value = event
  }

  func sanitizeSSID(_ ssid: String) -> String {
    var clean = ssid.lowercased()
    for omit in [" ", "-", "_", "5g", "2.4g", "2.4", "5"] {
      clean = clean.replacingOccurrences(of: omit, with: "")
    }
    return clean
  }

  func compareSSIDs(_ ssid1: String, _ ssid2: String) -> Bool {
    return sanitizeSSID(ssid1) == sanitizeSSID(ssid2)
  }

  func update() {
    self.detectedPairs.value = nil // always goes back to nil
    guard let interfaces: NSArray = CNCopySupportedInterfaces() else { return }
    for interface in interfaces {
      guard
        let interfaceInfo = CNCopyCurrentNetworkInfo(interface as! CFString) as NSDictionary?,
        let ssid = interfaceInfo[kCNNetworkInfoKeySSID as String] as? String,
        let bssid = interfaceInfo[kCNNetworkInfoKeyBSSID as String] as? String
        else { continue }
      
      let newRecord = WifiRecord(bssid: bssid, ssid: ssid, recordDate: now)

      // See if we were at a different place last cycle
      if let latest = self.latestWifiRecord.value, latest.bssid != newRecord.bssid {
        // see if we are flipping between two access points of same wifi
        if compareSSIDs(latest.ssid, newRecord.ssid) && newRecord.recordDate.timeIntervalSince(latest.recordDate) < 3600 {
          // alert everyone downstream that a potential pair exists at the same location
          self.detectedPairs.value = (latest, newRecord)
        } else {
          self.depart()
        }
        self.arrive(arrival: newRecord)
      } else if self.latestWifiRecord.value == nil {
        self.arrive(arrival: newRecord)
      } else {
        if case .unknown = SetSDK.instance.wifiLocationState.currentState.value {
          self.arrive(arrival: newRecord)
        } else {
          self.latestWifiRecord.value = newRecord
        }
      }
      return
    }
    // Whenever the record used to be set but is now nil:
    // Emit a departure
    if self.latestWifiRecord.value != nil {
      self.depart()
    }
    self.latestWifiRecord.value = nil
    return
  }


  /// Does a live check for Network and
  ///
  /// - Returns: returns the string of BSSID if it's available
  func getCurrentNetwork() -> (bssid: String, ssid: String, info: NSDictionary)? {
    guard let interfaces: NSArray = CNCopySupportedInterfaces() else { return nil }
    for interface in interfaces {
      guard
        let interfaceInfo = CNCopyCurrentNetworkInfo(interface as! CFString) as NSDictionary?,
        let ssid = interfaceInfo[kCNNetworkInfoKeySSID as String] as? String,
        let bssid = interfaceInfo[kCNNetworkInfoKeyBSSID as String] as? String
        else { continue }
      return (bssid, ssid, interfaceInfo)
    }
    return nil
  }

  override init() {
    super.init()
  }
}

