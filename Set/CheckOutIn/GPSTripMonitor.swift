import Foundation
import CoreLocation

internal final class GPSTripMonitor {

  var distance: CLLocationDistance {
    return route.enumerated().reduce(CLLocationDistance(0)) { distance, offsetAndElement in
      let nextOffset = offsetAndElement.offset + 1
      guard let nextLocation = route[safe: nextOffset] else { return distance }
      return distance + offsetAndElement.element.location.distance(from: nextLocation.location)
    }
  }

  var startTime: Date {
    return route.first!.location.timestamp
  }

  var duration: TimeInterval {
    return now.timeIntervalSince(startTime)
  }

  private let routeProvider: GPSRouteManager
  private let activityRecordProvider: ActivityRecordsProvider

  var route: [GPSPoint] = []
  var activities: [ActivityRecord] = []

  init(routeProvider: GPSRouteManager, activityRecordProvider: ActivityRecordsProvider) {
    self.routeProvider = routeProvider
    self.activityRecordProvider = activityRecordProvider
  }

  deinit {
    stop()
  }

  func start(withPoint point: GPSPoint? = nil, withRoute route: [GPSPoint] = [], withActivities activities: [ActivityRecord] = []) {
    // TODO: Revist this post-CoreData rewrite (route and activities will come from stored LocationState.trip)
    // point -> new point not yet stored in realm
    //       -> will be passed to routeProvider which will publish it
    //       -> will arrive back here via locationData subscription at which point it will be added to the route
    // route -> points loaded from realm -> already onRoute, shove them in
    self.route.append(contentsOf: route)
    // activities -> activities loaded from realm -> already onRoute, shove them in
    self.activities.append(contentsOf: activities)
    // if no point -> use last known point already onRoute
    //             -> will end up re-persisting it via SketchUpdate changed, but that's ok
    routeProvider.start(location: point ?? self.route.last)
  }

  func stop() {
    routeProvider.stop()
    route.removeAll()
    activities.removeAll()
  }
}
