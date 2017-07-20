import Foundation
import CoreLocation
import CoreMotion

class TripMonitor: NSObject {

  var distance: CLLocationDistance {
    return 0
  }

  var pimaryMode: TripMode {
    return .unknown
  }

  var startTime: Date {
    return route.first!.timestamp
  }

  var duration: TimeInterval {
    return Date().timeIntervalSince(startTime)
  }

  private let locationManager = CLLocationManager()
  private let activityManager = CMMotionActivityManager()

  fileprivate var route: [CLLocation] = []
  private var activities: [CMMotionActivity] = []

  private var currentlyMonitoredRegion: CLRegion?

  init(location: CLLocation) {
    super.init()

    process(location: location, withRadius: 1000)

    //locationManager.allowsBackgroundLocationUpdates = true
    //locationManager.pausesLocationUpdatesAutomatically = false
    locationManager.delegate = self

    locationManager.startMonitoringSignificantLocationChanges()

    guard CMMotionActivityManager.isActivityAvailable() else { return }
    activityManager.queryActivityStarting(from: location.timestamp, to: Date(), to: OperationQueue.main) { [weak self] activities, error in
      guard error == nil, let activities = activities else { return }
      self?.activities.append(contentsOf: activities)
    }
  }

  deinit {
    stopMonitoring()
  }

  func stopMonitoring() {
    locationManager.stopMonitoringSignificantLocationChanges()
    if let region = currentlyMonitoredRegion {
      locationManager.stopMonitoring(for: region)
    }
  }

  fileprivate func process(location: CLLocation?, withRadius radius: CLLocationDistance = 500) {
    // TODO: Tick for the system
    // TODO: Query for activities
    if let region = currentlyMonitoredRegion {
      locationManager.stopMonitoring(for: region)
    }
    let lastLocationTimestamp = route.last?.timestamp ?? Date.distantPast
    guard let location = location else { return }
    if location.timestamp > lastLocationTimestamp { // TODO: Accuracy etc?
      route.append(location)
    }
    let region = CLCircularRegion(center: location.coordinate, radius: radius, identifier: "trip-region")
    locationManager.startMonitoring(for: region)
    currentlyMonitoredRegion = region
  }
  
}

extension TripMonitor: CLLocationManagerDelegate {

  func locationManager(_ manager: CLLocationManager, didUpdateLocations locations: [CLLocation]) {
    process(location: locations.last)
  }

  func locationManager(_ manager: CLLocationManager, didExitRegion region: CLRegion) {
    process(location: manager.location)
  }
}
