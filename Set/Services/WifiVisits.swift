import CoreLocation
import RxSwift
import SystemConfiguration.CaptiveNetwork

class WifiVisits: NSObject, WifiVisitsProvider {

  var arrivalWifiRecord = Variable<WifiRecord?>(nil)
  var latestWifiRecord = Variable<WifiRecord?>(nil)

  lazy private(set) var events: Observable<WifiVisitsEvent> = self.eventsVariable
    .asObservable()
    .filter { $0 != nil }
    .map { $0! }
  let eventsVariable = Variable<WifiVisitsEvent?>(nil)

  func start() {
    self.update()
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

  func update() {
    guard let interfaces: NSArray = CNCopySupportedInterfaces() else { return }
    for interface in interfaces {
      guard
        let interfaceInfo = CNCopyCurrentNetworkInfo(interface as! CFString) as NSDictionary?,
        let ssid = interfaceInfo[kCNNetworkInfoKeySSID as String] as? String,
        let bssid = interfaceInfo[kCNNetworkInfoKeyBSSID as String] as? String
        else { continue }
      
      let newRecord = WifiRecord(bssid: bssid, ssid: ssid, recordDate: Date())





      // If it doesn't match our last record:
      // Emit a Departure
      // Set our lastWifiRecord to nil (for simple next step)
      if let latest = self.latestWifiRecord.value,
        latest.bssid != newRecord.bssid {
        self.depart()
      }

      // Any time the last record is nil:
      // Emit an arrival
      if self.latestWifiRecord.value == nil || self.latestWifiRecord.value?.bssid == newRecord.bssid {
        self.arrive(arrival: newRecord)
      }

      self.latestWifiRecord.value = newRecord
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

