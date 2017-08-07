import CoreLocation
import RxSwift

class WifiRecord {
  let id:         String
  let bssid:      String
  let ssid:       String
  let recordDate:  Date

  init(bssid: String, ssid: String, recordDate: Date) {
    self.id           = bssid
    self.bssid        = bssid
    self.ssid         = ssid
    self.recordDate   = recordDate
  }
}

struct WifiVisitsEvent: CustomStringConvertible {
  enum Action: CustomStringConvertible {
    case arrive(time: Date)
    case depart(arrivalTime: Date?, departureTime: Date)

    var description: String {
      switch  self {
      case .arrive(let time):
        return "Arrive at \(Globals.dateFormatter.string(from: time))"
      case .depart(_, let time):
        return "Depart at \(Globals.dateFormatter.string(from: time))"
      }
    }
  }

  let action: Action
  let id: String
  let bssid: String
  let ssid: String

  var primaryTimestamp: Date {
    switch action {
    case .arrive(let time):
      return time
    case .depart(_, let departureTime):
      return departureTime
    }
  }

  var description: String {
    return "\(String(describing: action)), ssid: \(ssid) bssid: \(bssid)"
  }
}

protocol WifiVisitsProvider: Updatable {
  var events: Observable<WifiVisitsEvent> { get }
  func start()
  func stop()
  func update()
}

