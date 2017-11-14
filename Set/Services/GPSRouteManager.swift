import Foundation
import CoreLocation

internal final class GPSRouteManager: NSObject, Trigger {

  let trigger: (TickType, @escaping () -> Void) -> Void

  fileprivate let locationManager = CLLocationManager()

  fileprivate var currentlyMonitoredRegion: CLRegion?
  fileprivate var started = false

  lazy private(set) var locationData: Observable<GPSPoint> = self.locationSubject.asObservable()
  private let locationSubject = PublishSubject<GPSPoint>()
  fileprivate var lastLocation: GPSPoint?

  init(trigger: @escaping (TickType, @escaping () -> Void) -> Void) {
    self.trigger = trigger
    super.init()
    locationManager.pausesLocationUpdatesAutomatically = false
    locationManager.delegate = self
  }

  func start(location: GPSPoint?) {
    started = true
    if case .authorizedAlways = CLLocationManager.authorizationStatus() {
      locationManager.allowsBackgroundLocationUpdates = true
      locationManager.startMonitoringSignificantLocationChanges()
    }
    process(point: location, withRadius: 1000)
  }

  func stop() {
    started = false
    locationManager.stopMonitoringSignificantLocationChanges()
    if let region = currentlyMonitoredRegion {
      locationManager.stopMonitoring(for: region)
    }
    lastLocation = nil
    currentlyMonitoredRegion = nil
  }

  fileprivate func process(point: GPSPoint?, withRadius radius: CLLocationDistance = 500) {
    if let region = currentlyMonitoredRegion {
      locationManager.stopMonitoring(for: region)
    }
    guard let point = point else { return }
    let lastLocationTimestamp = lastLocation?.location.timestamp ?? Date.distantPast
    if point.location.timestamp > lastLocationTimestamp { // TODO: Accuracy etc? Issue #179
      lastLocation = point
      // TODO: Is this sending the same location that a trip was initialized with???
      locationSubject.onNext(point)
      trigger(.gpsRoute(point: point)) {
        if case .authorizedAlways = CLLocationManager.authorizationStatus() {
          let region = CLCircularRegion(center: point.location.coordinate, radius: radius, identifier: "trip-region")
          region.notifyOnExit = true
          region.notifyOnEntry = false
          self.locationManager.startMonitoring(for: region)
          self.currentlyMonitoredRegion = region
        }
      }
    }
  }
}

extension GPSRouteManager: CLLocationManagerDelegate {

  func locationManager(_ manager: CLLocationManager, didUpdateLocations locations: [CLLocation]) {
    process(point: locations.last.flatMap { GPSPoint(location: $0, floor: $0.floor?.level) })
  }

  func locationManager(_ manager: CLLocationManager, didExitRegion region: CLRegion) {
    process(point: manager.location.flatMap { GPSPoint(location: $0, floor: $0.floor?.level) })
  }

  func locationManager(_ manager: CLLocationManager, didChangeAuthorization status: CLAuthorizationStatus) {
    switch status {
    case .authorizedAlways where started == true:
      locationManager.allowsBackgroundLocationUpdates = true
      locationManager.startMonitoringSignificantLocationChanges()
      process(point: lastLocation)
    default:
      locationManager.stopMonitoringSignificantLocationChanges()
      if let region = currentlyMonitoredRegion {
        locationManager.stopMonitoring(for: region)
      }
    }
  }
}
