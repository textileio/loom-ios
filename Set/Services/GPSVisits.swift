import CoreLocation

internal final class GPSVisits: NSObject, Trigger {

  let trigger: (TickType, @escaping () -> Void) -> Void

  lazy private(set) var enabled: Observable<Bool> = self.enabledVariable
    .asObservable()
    .distinctUntilChanged()
  let enabledVariable = Variable(false)

  private let locationManager = CLLocationManager()

  init(trigger: @escaping (TickType, @escaping () -> Void) -> Void) {
    self.trigger = trigger
    super.init()
    locationManager.delegate = self
    locationManager.pausesLocationUpdatesAutomatically = false
  }

  func start() {
    handleAuthorizationStatus()
  }

  func stop() {
    locationManager.stopMonitoringVisits()
    enabledVariable.value = false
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

extension GPSVisits: CLLocationManagerDelegate {

  func locationManager(_ manager: CLLocationManager, didVisit visit: CLVisit) {
    var action: VisitAction
    if visit.departureDate != .distantFuture {
      let arrivalTime: Date? = visit.arrivalDate != .distantPast ? visit.arrivalDate : nil
      action = .depart(arrivalTime: arrivalTime, departureTime: visit.departureDate)
    } else if visit.arrivalDate != .distantPast {
      action = .arrive(time: visit.arrivalDate)
    } else {
      action = .arrive(time: now)
    }
    trigger(.gpsVisit(event: GPSVisitEvent(action: action,
                                           coordinate: visit.coordinate,
                                           horizontalAccuracy: visit.horizontalAccuracy))) {}
  }

  func locationManager(_ manager: CLLocationManager, didChangeAuthorization status: CLAuthorizationStatus) {
    handleAuthorizationStatus(status)
  }
}
