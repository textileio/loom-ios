import CoreLocation
import RxSwift
import SystemConfiguration.CaptiveNetwork

class WifiVisits: NSObject, WifiVisitsProvider {

  var arrivalWifiRecord = Variable<WifiRecord?>(nil)
  var latestWifiRecord = Variable<WifiRecord?>(nil)
  var detectedPairs: Variable<(WifiRecord, WifiRecord)?> = Variable(nil)

  lazy private(set) var events: Observable<WifiVisitsEvent> = self.eventsVariable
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
    SetSDK.instance.notifier.displayNotification(body: event.description)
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
      
      let newRecord = WifiRecord(bssid: bssid, ssid: ssid, recordDate: Date())

      // See if we were at a different place last cycle
      if let latest = self.latestWifiRecord.value, latest.bssid != newRecord.bssid {
        // see if we are flipping between two access points of same wifi
        if compareSSIDs(latest.ssid, newRecord.ssid) && newRecord.recordDate.timeIntervalSince(latest.recordDate) < 3600 {
          // alert everyone downstream that a potential pair exists at the same location
          self.detectedPairs.value = (latest, newRecord)
          // skip a depart this time and jump to an arrival
          // it means we'll never get transitions between two similar wifi names
          self.arrive(arrival: newRecord)
        } else {
          // no pair found, trigger a depart + arrive so that we get the transition
          self.depart()
          self.arrive(arrival: newRecord)
        }
      } else if self.latestWifiRecord.value == nil {
        self.arrive(arrival: newRecord)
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

  override init() {
    super.init()
  }
}

