import CoreLocation
import RxSwift

struct VisitsEvent {
  enum Action {
    case arrive
    case depart
  }
  let action: Action
  let timestamp: Date
  let coordinate: CLLocationCoordinate2D
  let horizontalAccuray: CLLocationAccuracy
}

protocol VisitsProvider {
  var events: Observable<VisitsEvent> { get }
  func start()
  func stop()
}
