import CoreLocation
import RxSwift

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
