import CoreLocation
import RxSwift

internal struct VisitsEvent: CustomStringConvertible {
  let action: VisitsAction
  let coordinate: CLLocationCoordinate2D
  let horizontalAccuracy: CLLocationAccuracy

  var description: String {
    return "\(String(describing: action)), acc: \(horizontalAccuracy)"
  }
}

internal protocol VisitsProvider {
  var enabled: Observable<Bool> { get }
  var events: Observable<VisitsEvent> { get }
  func start()
  func stop()
}

internal protocol VisitsSimulation: VisitsProvider {
  func resetData()
  func simulate() -> Bool
}
