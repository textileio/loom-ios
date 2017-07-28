import Foundation
import CoreLocation
import RxSwift

class ProductionRouteProvider: NSObject, RouteProvider {

  lazy private(set) var locationData: Observable<CLLocation> = self.locationSubject.asObservable()

  private let locationSubject = PublishSubject<CLLocation>()
  private let locationManager = CLLocationManager()
  private var lastLocation: CLLocation?
  private var currentlyMonitoredRegion: CLRegion?

  override init() {
    super.init()
    locationManager.allowsBackgroundLocationUpdates = true
    locationManager.pausesLocationUpdatesAutomatically = false
    locationManager.delegate = self
  }

  func start(location: CLLocation?) {
    locationManager.startMonitoringSignificantLocationChanges()
    process(location: location, withRadius: 1000)
  }

  func stop() {
    locationManager.stopMonitoringSignificantLocationChanges()
    if let region = currentlyMonitoredRegion {
      locationManager.stopMonitoring(for: region)
    }
    lastLocation = nil
    currentlyMonitoredRegion = nil
  }

  fileprivate func process(location: CLLocation?, withRadius radius: CLLocationDistance = 500) {
    if let region = currentlyMonitoredRegion {
      locationManager.stopMonitoring(for: region)
    }
    let lastLocationTimestamp = lastLocation?.timestamp ?? Date.distantPast
    guard let location = location else { return }
    if location.timestamp > lastLocationTimestamp { // TODO: Accuracy etc?
      lastLocation = location
      locationSubject.onNext(location)
    }
    let region = CLCircularRegion(center: location.coordinate, radius: radius, identifier: "trip-region")
    locationManager.startMonitoring(for: region)
    currentlyMonitoredRegion = region
  }
}

extension ProductionRouteProvider: CLLocationManagerDelegate {

  func locationManager(_ manager: CLLocationManager, didUpdateLocations locations: [CLLocation]) {
    process(location: locations.last)
  }

  func locationManager(_ manager: CLLocationManager, didExitRegion region: CLRegion) {
    process(location: manager.location)
  }
}
