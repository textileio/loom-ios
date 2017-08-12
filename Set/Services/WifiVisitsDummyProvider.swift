import Foundation
import CoreLocation
import RxSwift

func simulationWifiData (_ refDate: Double = 504576000.0) -> Array<WifiVisitsEvent> {
  return [
  WifiVisitsEvent.init(
    action: .arrive(time: Date(timeIntervalSinceReferenceDate: refDate).addingTimeInterval(60*60*0)),
    bssid: "12345",
    ssid: "Echo5G"
  ),
  WifiVisitsEvent.init(
    action: .depart(arrivalTime: Date(timeIntervalSinceReferenceDate: refDate).addingTimeInterval(60*60*0), departureTime: Date(timeIntervalSinceReferenceDate: refDate).addingTimeInterval(60*60*1)),
    bssid: "12345",
    ssid: "Echo5G"
  ),
  WifiVisitsEvent.init(
    action: .arrive(time: Date(timeIntervalSinceReferenceDate: refDate).addingTimeInterval(60*60*2)),
    bssid: "22345",
    ssid: "Emerald Hills"
  ),
  WifiVisitsEvent.init(
    action: .depart(arrivalTime: Date(timeIntervalSinceReferenceDate: refDate).addingTimeInterval(60*60*2), departureTime: Date(timeIntervalSinceReferenceDate: refDate).addingTimeInterval(60*60*3)),
    bssid: "22345",
    ssid: "Emerald Hills"
  ),
  WifiVisitsEvent.init(
    action: .arrive(time: Date(timeIntervalSinceReferenceDate: refDate).addingTimeInterval(60*60*4)),
    bssid: "12345",
    ssid: "Echo5G"
  ),
  WifiVisitsEvent.init(
    action: .depart(arrivalTime: Date(timeIntervalSinceReferenceDate: refDate).addingTimeInterval(60*60*4), departureTime: Date(timeIntervalSinceReferenceDate: refDate).addingTimeInterval(60*60*5)),
    bssid: "12345",
    ssid: "Echo5G"
  ),
  WifiVisitsEvent.init(
    action: .arrive(time: Date(timeIntervalSinceReferenceDate: refDate).addingTimeInterval(60*60*6)),
    bssid: "32345",
    ssid: "Flywheel 5g"
  ),
  WifiVisitsEvent.init(
    action: .depart(arrivalTime: Date(timeIntervalSinceReferenceDate: refDate).addingTimeInterval(60*60*6), departureTime: Date(timeIntervalSinceReferenceDate: refDate).addingTimeInterval(60*60*7)),
    bssid: "32345",
    ssid: "Flywheel 5g"
  )
  ]
}

class WifiVisitsDummyProvider: WifiVisitsSimulation {

  var data = simulationWifiData()

  var arrivalWifiRecord = Variable<WifiRecord?>(nil)
  var latestWifiRecord = Variable<WifiRecord?>(nil)

  lazy private(set) var events: Observable<WifiVisitsEvent> = self.eventsVariable
    .asObservable()
    .filter { $0 != nil }
    .map { $0! }
  let eventsVariable = Variable<WifiVisitsEvent?>(nil)

  func start() {
//    data.forEach { event in
//      eventsVariable.value = event
//      switch(event.action) {
//      case .arrive(let time):
//        latestWifiRecord.value  = WifiRecord(bssid: event.bssid, ssid: event.ssid, recordDate: time)
//        arrivalWifiRecord.value = WifiRecord(bssid: event.bssid, ssid: event.ssid, recordDate: time)
//      case .depart:
//        latestWifiRecord.value = nil
//        arrivalWifiRecord.value = nil
//      }
//    }
  }

  func stop() {
  }
  
  func update() {
  }

  func resetData() {
    data = simulationWifiData(504576000.0 + 60*60*7)
  }

  func simulate() -> Bool {
    if data.count > 0 {
      let event = data.remove(at: 0)
      switch(event.action) {
      case .arrive(let time):
        latestWifiRecord.value  = WifiRecord(bssid: event.bssid, ssid: event.ssid, recordDate: time)
        arrivalWifiRecord.value = WifiRecord(bssid: event.bssid, ssid: event.ssid, recordDate: time)
      case .depart:
        latestWifiRecord.value = nil
        arrivalWifiRecord.value = nil
      }
      // Event update must come AFTER update of state variables
      eventsVariable.value = event
      return true
    }
    return false
  }
}
