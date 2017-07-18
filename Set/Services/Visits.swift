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

class Visits: NSObject, VisitsProvider {

  lazy private(set) var events: Observable<VisitsEvent> = self.eventsVariable
    .asObservable()
    .filter { $0 != nil }
    .map { $0! }
  let eventsVariable = Variable<VisitsEvent?>(nil)

  private let locationManager = CLLocationManager()

  func start() {
    locationManager.requestAlwaysAuthorization()
    locationManager.startMonitoringVisits()
  }

  func stop() {
    locationManager.stopMonitoringVisits()
  }

  override init() {
    super.init()
    locationManager.delegate = self
    locationManager.allowsBackgroundLocationUpdates = true
    locationManager.pausesLocationUpdatesAutomatically = false
  }
}

extension Visits: CLLocationManagerDelegate {
  func locationManager(_ manager: CLLocationManager, didVisit visit: CLVisit) {
    var a: VisitsEvent.Action?
    var d: Date?
    if visit.departureDate != Date.distantFuture {
      a = .depart
      d = visit.departureDate
    } else if visit.arrivalDate != .distantPast {
      a = .arrive
      d = visit.arrivalDate
    }
    guard let action = a, let date = d else { return }
    eventsVariable.value = VisitsEvent(
      action: action,
      timestamp: date,
      coordinate: visit.coordinate,
      horizontalAccuray: visit.horizontalAccuracy
    )
  }
}
