import Foundation
import CoreLocation
import RxSwift

class WifiVisitsDummyProvider: WifiVisitsProvider {

  let data = [
    WifiVisitsEvent.init(
      action: .arrive(time: Date(timeIntervalSinceReferenceDate: 504576000.0).addingTimeInterval(60*60*0)),
      id: "12345",
      bssid: "12345",
      ssid: "Echo5G"
    ),
    WifiVisitsEvent.init(
      action: .depart(arrivalTime: Date(timeIntervalSinceReferenceDate: 504576000.0).addingTimeInterval(60*60*0), departureTime: Date().addingTimeInterval(60*60*1)),
      id: "12345",
      bssid: "12345",
      ssid: "Echo5G"
    ),
    WifiVisitsEvent.init(
      action: .arrive(time: Date(timeIntervalSinceReferenceDate: 504576000.0).addingTimeInterval(60*60*2)),
      id: "22345",
      bssid: "22345",
      ssid: "Emerald Hills"
    ),
    WifiVisitsEvent.init(
      action: .depart(arrivalTime: Date(timeIntervalSinceReferenceDate: 504576000.0).addingTimeInterval(60*60*2), departureTime: Date().addingTimeInterval(60*60*3)),
      id: "22345",
      bssid: "22345",
      ssid: "Emerald Hills"
    ),
    WifiVisitsEvent.init(
      action: .arrive(time: Date(timeIntervalSinceReferenceDate: 504576000.0).addingTimeInterval(60*60*4)),
      id: "12345",
      bssid: "12345",
      ssid: "Echo5G"
    ),
    WifiVisitsEvent.init(
      action: .depart(arrivalTime: Date(timeIntervalSinceReferenceDate: 504576000.0).addingTimeInterval(60*60*4), departureTime: Date().addingTimeInterval(60*60*5)),
      id: "12345",
      bssid: "12345",
      ssid: "Echo5G"
    ),
    WifiVisitsEvent.init(
      action: .arrive(time: Date(timeIntervalSinceReferenceDate: 504576000.0).addingTimeInterval(60*60*6)),
      id: "32345",
      bssid: "32345",
      ssid: "Flywheel 5g"
    ),
    WifiVisitsEvent.init(
      action: .depart(arrivalTime: Date(timeIntervalSinceReferenceDate: 504576000.0).addingTimeInterval(60*60*6), departureTime: Date().addingTimeInterval(60*60*7)),
      id: "32345",
      bssid: "32345",
      ssid: "Flywheel 5g"
    )
  ]

  var arrivalWifiRecord = Variable<WifiRecord?>(nil)
  var latestWifiRecord = Variable<WifiRecord?>(nil)

  lazy private(set) var events: Observable<WifiVisitsEvent> = self.eventsVariable
    .asObservable()
    .filter { $0 != nil }
    .map { $0! }
  let eventsVariable = Variable<WifiVisitsEvent?>(nil)

  func start() {

    data.forEach { event in
      eventsVariable.value = event
      switch(event.action) {
      case .arrive(let time):
        latestWifiRecord.value  = WifiRecord(bssid: event.bssid, ssid: event.ssid, recordDate: time)
        arrivalWifiRecord.value = WifiRecord(bssid: event.bssid, ssid: event.ssid, recordDate: time)
      case .depart:
        latestWifiRecord.value = nil
        arrivalWifiRecord.value = nil
      }
    }
  }

  func stop() {
  }
  
  func update() {
  }
}
