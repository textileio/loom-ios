import CoreLocation
import RxSwift

enum VisitsAction: CustomStringConvertible {
  case arrive(time: Date)
  case depart(arrivalTime: Date?, departureTime: Date)

  var primaryTimestamp: Date {
    switch self {
    case .arrive(let time):
      return time
    case .depart(_, let departureTime):
      return departureTime
    }
  }

  var secondaryTimestamp: Date? {
    switch self {
    case .arrive:
      return nil
    case .depart(_, let departureTime):
      return departureTime
    }
  }

  var eventType: String {
    switch self {
    case .arrive:
      return "arrive"
    case .depart:
      return "depart"
    }
  }

  var description: String {
    switch  self {
    case .arrive(let time):
      return "Arrive at \(Globals.dateFormatter.string(from: time))"
    case .depart(_, let time):
      return "Depart at \(Globals.dateFormatter.string(from: time))"
    }
  }
}

struct VisitsEvent: CustomStringConvertible {
  let action: VisitsAction
  let coordinate: CLLocationCoordinate2D
  let horizontalAccuracy: CLLocationAccuracy

  var description: String {
    return "\(String(describing: action)), acc: \(horizontalAccuracy)"
  }
}

protocol VisitsProvider {
  var enabled: Observable<Bool> { get }
  var events: Observable<VisitsEvent> { get }
  func start()
  func stop()
}

protocol VisitsSimulation: VisitsProvider {
  func resetData()
  func simulate() -> Bool
}
