import Foundation
import CoreLocation
import RxSwift

internal final class TripMonitor {

  var distance: CLLocationDistance {
    return route.enumerated().reduce(CLLocationDistance(0)) { distance, offsetAndElement in
      let nextOffset = UInt(offsetAndElement.offset + 1)
      guard let nextLocation = route[safe: nextOffset] else { return distance }
      return distance + offsetAndElement.element.location.distance(from: nextLocation.location)
    }
  }

  var pimaryMode: ActivityType {
    let results = activities
      .filter { $0.unknown == false }
      .enumerated().reduce([ActivityType : TimeInterval]()) { results, offsetAndElement in
        var results = results
        let nextOffset = UInt(offsetAndElement.offset + 1)
        // FIXME: The last activity duration is calculated relative to the current time. Since 
        // there can be a delay in queried motion activity data, this could mean that the activity
        // of the last logged ActivityRecord is getting too much duration.
        // Issue #172
        let nextActivityRecordStartDate = activities[safe: nextOffset]?.timestamp ?? Date()
        let duration = nextActivityRecordStartDate.timeIntervalSince(offsetAndElement.element.timestamp)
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
    return route.first!.location.timestamp
  }

  var duration: TimeInterval {
    return Date().timeIntervalSince(startTime)
  }

  private let routeProvider: RouteProvider
  private let activityRecordProvider: ActivityRecordProvider

  var route: [Point] = []
  lazy private(set) var routeUpdates: Observable<SketchUpdate<Point>> = self.latestRouteUpdate
    .asObservable()
    .filter { $0 != nil }
    .map { $0! }
    .share()
  let latestRouteUpdate: Variable<SketchUpdate<Point>?> = Variable(nil)

  var activities: [ActivityRecord] = []
  lazy private(set) var activityUpdates: Observable<SketchUpdate<ActivityRecord>> = self.latestActivityUpdate
    .asObservable()
    .filter { $0 != nil }
    .map { $0! }
    .share()
  let latestActivityUpdate: Variable<SketchUpdate<ActivityRecord>?> = Variable(nil)

  private var disposeBag = DisposeBag()

  init(routeProvider: RouteProvider, activityRecordProvider: ActivityRecordProvider) {
    self.routeProvider = routeProvider
    self.activityRecordProvider = activityRecordProvider
  }

  deinit {
    stop()
  }

  func start(withPoint point: Point? = nil, withRoute route: [Point] = [], withActivities activities: [ActivityRecord] = []) {
    // point -> new point not yet stored in realm
    //       -> will be passed to routeProvider which will publish it
    //       -> will arrive back here via locationData subscription at which point it will be added to the route
    // route -> points loaded from realm -> already onRoute, shove them in
    self.route.append(contentsOf: route)
    // activities -> activities loaded from realm -> already onRoute, shove them in
    self.activities.append(contentsOf: activities)
    queryActivities()
    // if no point -> use last known point already onRoute
    //             -> will end up re-persisting it via SketchUpdate changed, but that's ok
    routeProvider.start(location: point ?? self.route.last)
    routeProvider.locationData
      .observeOn(Globals.mainAsyncScheduler)
      .bind { [weak self] point in
        self?.addPointToRoute(point: point)
        SetSDK.instance.notifier.displayNotification(body: "Distance: \(String(describing: self?.distance))")
        self?.queryActivities()
      }
      .disposed(by: disposeBag)
  }

  func addPointToRoute(point: Point) {
    let updated = point.update(onRoute: true)
    route.append(updated)
    var routeUpdate = SketchUpdate<Point>()
    routeUpdate.changed.insert(updated)
    latestRouteUpdate.value = routeUpdate
  }

  func addActivitiesToRoute(records: [ActivityRecord]) {
    let updated = records.map { $0.update(onRoute: true) }
    activities.append(contentsOf: updated)
    var activityUpdate = SketchUpdate<ActivityRecord>()
    for record in updated {
      activityUpdate.changed.insert(record)
    }
    latestActivityUpdate.value = activityUpdate
  }

  func removeOnRouteFlagAndAddInSummaryFlagToCurrentRoute() {
    let summarized = route.map { $0.update(onRoute: false, inSummary: true) }
    var routeUpdate = SketchUpdate<Point>()
    for point in summarized {
      routeUpdate.changed.insert(point)
    }
    latestRouteUpdate.value = routeUpdate
  }

  func removeAllFlagsFromCurrentRoute() {
    let cleared = route.map { $0.update(onRoute: false, inSummary: false) }
    var update = SketchUpdate<Point>()
    for point in cleared {
      update.changed.insert(point)
    }
    latestRouteUpdate.value = update
  }

  func removeAllFlags(fromRoute route: [Point]) {
    let cleared = route.map { $0.update(onRoute: false, inSummary: false) }
    var update = SketchUpdate<Point>()
    for point in cleared {
      update.changed.insert(point)
    }
    latestRouteUpdate.value = update
  }

  func removeAllFlagsFromCurrentActivities() {
    let cleared = activities.map { $0.update(onRoute: false) }
    var update = SketchUpdate<ActivityRecord>()
    for record in cleared {
      update.changed.insert(record)
    }
    latestActivityUpdate.value = update
  }

  func stop() {
    routeProvider.stop()
    route.removeAll()
    activities.removeAll()
    disposeBag = DisposeBag()
  }

  private func queryActivities() {
    guard
      SetSDK.instance.latestUserInfo.value.motionActivityEnabled,
      let startDate = activities.last?.timestamp ?? route.first?.location.timestamp,
      let endDate = route.last?.location.timestamp
    else { return }
    activityRecordProvider.queryActivityStarting(from: startDate, to: endDate, forceUpdate: true) { [weak self] activities in
      self?.addActivitiesToRoute(records: Array(activities))
      SetSDK.instance.notifier.displayNotification(title: "Updated Activities", body: "Primary mode: \(String(describing: self?.pimaryMode))")
    }
  }
}
