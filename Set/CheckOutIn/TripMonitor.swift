import Foundation
import CoreLocation

class TripMonitor {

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

  private let routeProvider: RouteProvider
  private let activityRecordProvider: ActivityRecordProvider

  fileprivate var route: [CLLocation]
  private var activities: [ActivityRecord]

  init(route: [CLLocation], activities: [ActivityRecord], routeProvider: RouteProvider, activityRecordProvider: ActivityRecordProvider) {
    self.route = route
    self.activities = activities
    self.routeProvider = routeProvider
    self.activityRecordProvider = activityRecordProvider
  }

  deinit {
    stopMonitoring()
  }

  func startMonitoring(fromLocation location: CLLocation?) {
    routeProvider.start(location: location)
    // TODO: Bind to the route provider data and query the activity record provider whenever we get a next
  }

  func stopMonitoring() {
    routeProvider.stop()
    route.removeAll()
    activities.removeAll()
  }
}
