import Foundation
import CoreLocation
import RxSwift

class ProductionRouteProvider: NSObject, RouteProvider {

  lazy private(set) var locationData: Observable<Point> = self.locationSubject.asObservable()

  private let locationSubject = PublishSubject<Point>()
  fileprivate let locationManager = CLLocationManager()
  fileprivate var lastLocation: Point?
  fileprivate var currentlyMonitoredRegion: CLRegion?
  fileprivate var started = false

  override init() {
    super.init()
    locationManager.allowsBackgroundLocationUpdates = true
    locationManager.pausesLocationUpdatesAutomatically = false
    locationManager.delegate = self
  }

  func start(location: Point?) {
    started = true
    if case .authorizedAlways = CLLocationManager.authorizationStatus() {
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

  fileprivate func process(point: Point?, withRadius radius: CLLocationDistance = 500) {
    if let region = currentlyMonitoredRegion {
      locationManager.stopMonitoring(for: region)
    }
    guard let point = point else { return }
    let lastLocationTimestamp = lastLocation?.location.timestamp ?? Date.distantPast
    if point.location.timestamp > lastLocationTimestamp { // TODO: Accuracy etc? Issue #179
      SetSDK.instance.notifier.displayNotification(body: "processing location")
      lastLocation = point
      locationSubject.onNext(point) // TODO: Is this sending the same location that a trip was initialized with???
      if case .authorizedAlways = CLLocationManager.authorizationStatus() {
        let region = CLCircularRegion(center: point.location.coordinate, radius: radius, identifier: "trip-region")
        region.notifyOnExit = true
        region.notifyOnEntry = false
        locationManager.startMonitoring(for: region)
        currentlyMonitoredRegion = region
      }
    }
  }
}

extension ProductionRouteProvider: CLLocationManagerDelegate {

  func locationManager(_ manager: CLLocationManager, didUpdateLocations locations: [CLLocation]) {
    SetSDK.instance.notifier.displayNotification(body: "sig location update")
    process(point: locations.last.flatMap { Point(type: .trip, location: $0) })
  }

  func locationManager(_ manager: CLLocationManager, didExitRegion region: CLRegion) {
    SetSDK.instance.notifier.displayNotification(body: "geofence exit")
    process(point: manager.location.flatMap { Point(type: .trip, location: $0) })
  }

  func locationManager(_ manager: CLLocationManager, didChangeAuthorization status: CLAuthorizationStatus) {
    switch status {
    case .authorizedAlways where started == true:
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
