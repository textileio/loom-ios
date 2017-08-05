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
    let results = activities.enumerated().reduce([ActivityType : TimeInterval]()) { results, offsetAndElement in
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

  private var disposeBag = DisposeBag()

  init(routeProvider: RouteProvider, activityRecordProvider: ActivityRecordProvider) {
    self.routeProvider = routeProvider
    self.activityRecordProvider = activityRecordProvider
  }

  deinit {
    stop()
  }

  func start(withPoint point: Point? = nil, withRoute route: [Point] = [], withActivities activities: [ActivityRecord] = []) {
    if let point = point {
      addPointToRoute(point: point)
    }
    self.activities.append(contentsOf: activities)
    queryActivities()
    routeProvider.start(location: self.route.last)
    routeProvider.locationData
      .bind { [weak self] point in
        self?.addPointToRoute(point: point)
        SetSDK.instance.notifier.displayNotification(body: "Distance: \(String(describing: self?.distance))")
        self?.queryActivities()
      }
      .disposed(by: disposeBag)
  }

  func addPointToRoute(point: Point) {
    guard point.onRoute == true else { return }
    route.append(point)
    var routeUpdate = SketchUpdate<Point>()
    routeUpdate.added.insert(point)
    latestRouteUpdate.value = routeUpdate
  }

  func summarizeCurrentRoute() {
    let cleared = route.map { $0.update(onRoute: false, inSummary: true) }
    var routeUpdate = SketchUpdate<Point>()
    for point in cleared {
      routeUpdate.changed.insert(point)
    }
    latestRouteUpdate.value = routeUpdate
  }

  func clear(route: [Point]) {
    let cleared = route.map { $0.update(onRoute: false, inSummary: false) }
    var routeUpdate = SketchUpdate<Point>()
    for point in cleared {
      routeUpdate.changed.insert(point)
    }
    latestRouteUpdate.value = routeUpdate
  }

  func stop() {
    routeProvider.stop()
    route.removeAll()
    activities.removeAll()
    disposeBag = DisposeBag()
  }

  private func queryActivities() {
    guard let startDate = route.last?.location.timestamp else { return }
    activityRecordProvider.queryActivityStarting(from: startDate, to: Date()) { [weak self] activities in
      self?.activities.append(contentsOf: activities)
      SetSDK.instance.notifier.displayNotification(title: "Updated Activities", body: "Primary mode: \(String(describing: self?.pimaryMode))")
    }
  }
}
