import CoreLocation
import RxSwift

struct VisitsEvent: CustomStringConvertible {
  enum Action: CustomStringConvertible {
    case arrive
    case depart

    var description: String {
      switch  self {
      case .arrive:
        return "Arrive"
      case .depart:
        return "Depart"
      }
    }
  }

  let action: Action
  let timestamp: Date
  let coordinate: CLLocationCoordinate2D
  let horizontalAccuray: CLLocationAccuracy

  var description: String {
    return "\(String(describing: action)), \(Globals.dateFormatter.string(from: timestamp)), acc: \(horizontalAccuray)"
  }
}

protocol VisitsProvider {
  var events: Observable<VisitsEvent> { get }
  func start()
  func stop()
}
