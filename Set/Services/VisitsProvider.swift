import CoreLocation
import RxSwift

struct VisitsEvent: CustomStringConvertible {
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
  let coordinate: CLLocationCoordinate2D
  let horizontalAccuray: CLLocationAccuracy

  var primaryTimestamp: Date {
    switch action {
    case .arrive(let time):
      return time
    case .depart(_, let departureTime):
      return departureTime
    }
  }

  var description: String {
    return "\(String(describing: action)), acc: \(horizontalAccuray)"
  }
}

protocol VisitsProvider {
  var events: Observable<VisitsEvent> { get }
  func start()
  func stop()
}
