import CoreLocation

internal final class Visits: NSObject, VisitsProvider {

  lazy private(set) var enabled: Observable<Bool> = self.enabledVariable
    .asObservable()
    .distinctUntilChanged()
  let enabledVariable = Variable(false)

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
    enabledVariable.value = false
  }

  override init() {
    super.init()
    locationManager.delegate = self
    locationManager.pausesLocationUpdatesAutomatically = false
  }

  fileprivate func handleAuthorizationStatus(_ status: CLAuthorizationStatus? = nil) {
    let status = status ?? CLLocationManager.authorizationStatus()
    switch status {
    case .authorizedAlways:
      locationManager.allowsBackgroundLocationUpdates = true
      locationManager.startMonitoringVisits()
      enabledVariable.value = true
    default:
      locationManager.stopMonitoringVisits()
      enabledVariable.value = false
    }
  }
}

extension Visits: CLLocationManagerDelegate {
  func locationManager(_ manager: CLLocationManager, didVisit visit: CLVisit) {
    print(Date(), #file, #function, to: &TextLog.log)
    var a: VisitsAction?
    if visit.departureDate != .distantFuture {
      let arrivalTime: Date? = visit.arrivalDate != .distantPast ? visit.arrivalDate : nil
      a = .depart(arrivalTime: arrivalTime, departureTime: visit.departureDate)
    } else if visit.arrivalDate != .distantPast {
      a = .arrive(time: visit.arrivalDate)
    }
    guard let action = a else { return }
    let event = VisitsEvent(
      action: action,
      coordinate: visit.coordinate,
      horizontalAccuracy: visit.horizontalAccuracy
    )
    eventsVariable.value = event
  }

  func locationManager(_ manager: CLLocationManager, didChangeAuthorization status: CLAuthorizationStatus) {
    print(Date(), #file, #function, to: &TextLog.log)
    handleAuthorizationStatus(status)
  }
}
