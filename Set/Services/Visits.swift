import CoreLocation
import RxSwift

class Visits: NSObject, VisitsProvider {

  lazy private(set) var events: Observable<VisitsEvent> = self.eventsVariable
    .asObservable()
    .filter { $0 != nil }
    .map { $0! }
  let eventsVariable = Variable<VisitsEvent?>(nil)

  private let locationManager = CLLocationManager()

  func start() {
    handleAuthorizationStatus()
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

  fileprivate func handleAuthorizationStatus(_ status: CLAuthorizationStatus? = nil) {
    let status = status ?? CLLocationManager.authorizationStatus()
    switch status {
    case .restricted, .denied:
      locationManager.stopMonitoringVisits()
    case .authorizedAlways:
      locationManager.startMonitoringVisits()
    default:
      break
    }
  }
}

extension Visits: CLLocationManagerDelegate {
  func locationManager(_ manager: CLLocationManager, didVisit visit: CLVisit) {
    var a: VisitsEvent.Action?
    if visit.departureDate != Date.distantFuture {
      let arrivalTime: Date? = visit.arrivalDate != .distantPast ? visit.arrivalDate : nil
      a = .depart(arrivalTime: arrivalTime, departureTime: visit.departureDate)
    } else if visit.arrivalDate != .distantPast {
      a = .arrive(time: visit.arrivalDate)
    }
    guard let action = a else { return }
    let event = VisitsEvent(
      action: action,
      coordinate: visit.coordinate,
      horizontalAccuray: visit.horizontalAccuracy
    )
    eventsVariable.value = event
    SetSDK.instance.notifier.displayNotification(body: event.description)
  }

  func locationManager(_ manager: CLLocationManager, didChangeAuthorization status: CLAuthorizationStatus) {
    handleAuthorizationStatus(status)
  }
}
