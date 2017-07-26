import Foundation
import CoreLocation
import CoreMotion

struct ActivityRecord {
  let activity: SetActivityType
  let startDate: Date
}

class TripMonitor: NSObject {

  var distance: CLLocationDistance {
    return route.enumerated().reduce(CLLocationDistance(0)) { distance, offsetAndElement in
      let nextOffset = UInt(offsetAndElement.offset + 1)
      guard let nextLocation = route[safe: nextOffset] else { return distance }
      return distance + offsetAndElement.element.distance(from: nextLocation)
    }
  }

  var pimaryMode: SetActivityType {
    let results = activities.enumerated().reduce([SetActivityType : TimeInterval]()) { results, offsetAndElement in
      var results = results
      let nextOffset = UInt(offsetAndElement.offset + 1)
      // FIXME: The last activity duration is calculated relative to the current time. Since 
      // there can be a delay in queried motion activity data, this could mean that the activity
      // of the last logged ActivityRecord is getting too much duration.
      let nextActivityRecordStartDate = activities[safe: nextOffset]?.startDate ?? Date()
      let duration = nextActivityRecordStartDate.timeIntervalSince(offsetAndElement.element.startDate)
      let currentDuration = results[offsetAndElement.element.activity] ?? 0
      results[offsetAndElement.element.activity] = currentDuration + duration
      return results
    }
    let maxItem = results.max { left, right -> Bool in
      if left.value == right.value {
        return left.key.rawValue < right.key.rawValue
      } else {
        return left.value < right.value
      }
    }
    return maxItem?.key ?? .unknown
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
  private var activities: [ActivityRecord] = []

  private var currentlyMonitoredRegion: CLRegion?

  init(location: CLLocation) {
    super.init()

    process(location: location, withRadius: 1000)

    //locationManager.allowsBackgroundLocationUpdates = true
    //locationManager.pausesLocationUpdatesAutomatically = false
    locationManager.delegate = self

    locationManager.startMonitoringSignificantLocationChanges()

    guard CMMotionActivityManager.isActivityAvailable() else { return }
    activityManager.queryActivityStarting(from: location.timestamp, to: Date(), to: OperationQueue.main) { [weak self] activities in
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

extension CMMotionActivityManager {
  func queryActivityStarting(from start: Date, to end: Date, to queue: OperationQueue, withHandler handler: @escaping ([ActivityRecord]) -> Void) {
    queryActivityStarting(from: start, to: end, to: queue) { activities, error in
      guard error == nil, let activities = activities else {
        handler([])
        return
      }
      let activityRecords = activities
        .filter { $0.confidence == .high }
        .map { $0.toActivityRecord() }
      handler(activityRecords)
    }
  }
}

extension CMMotionActivity {
  func toActivityRecord() -> ActivityRecord {
    let activityType: SetActivityType
    if walking {
      activityType = .walking
    } else if running {
      activityType = .running
    } else if cycling {
      activityType = .cycling
    } else if automotive {
      activityType = .automotive // Should be before stationary since both may be true, i.e., let's not get stop lights
    } else if stationary {
      activityType = .stationary
    } else {
      activityType = .unknown
    }
    return ActivityRecord(activity: activityType, startDate: self.startDate)
  }
}
