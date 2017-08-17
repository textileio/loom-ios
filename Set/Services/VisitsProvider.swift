import CoreLocation
import RxSwift

enum VisitsAction: CustomStringConvertible {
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

struct VisitsEvent: CustomStringConvertible {
  let action: VisitsAction
  let coordinate: CLLocationCoordinate2D
  let horizontalAccuracy: CLLocationAccuracy

  var primaryTimestamp: Date {
    switch action {
    case .arrive(let time):
      return time
    case .depart(_, let departureTime):
      return departureTime
    }
  }

  var description: String {
    return "\(String(describing: action)), acc: \(horizontalAccuracy)"
  }
}

protocol VisitsProvider {
  var enabled: Observable<Bool> { get }
  var events: Observable<VisitsEvent> { get }
  var enabledVariable: Variable<Bool> { get }
  func start()
  func stop()
}

protocol VisitsSimulation: VisitsProvider {
  func resetData()
  func simulate() -> Bool
}
