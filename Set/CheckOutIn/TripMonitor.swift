import Foundation
import CoreLocation
import RxSwift

internal struct TripRoute {
  var points: [Point]
}

internal struct TripActivities {
  var records: [ActivityRecord]
}

internal final class TripMonitor {

  var distance: CLLocationDistance {
    return route.value.points.enumerated().reduce(CLLocationDistance(0)) { distance, offsetAndElement in
      let nextOffset = UInt(offsetAndElement.offset + 1)
      guard let nextLocation = route.value.points[safe: nextOffset] else { return distance }
      return distance + offsetAndElement.element.location.distance(from: nextLocation.location)
    }
  }

  var pimaryMode: ActivityType {
    let results = activities.value.records.enumerated().reduce([ActivityType : TimeInterval]()) { results, offsetAndElement in
      var results = results
      let nextOffset = UInt(offsetAndElement.offset + 1)
      // FIXME: The last activity duration is calculated relative to the current time. Since 
      // there can be a delay in queried motion activity data, this could mean that the activity
      // of the last logged ActivityRecord is getting too much duration.
      // Issue #172
      let nextActivityRecordStartDate = activities.value.records[safe: nextOffset]?.timestamp ?? Date()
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
    return route.value.points.first!.location.timestamp
  }

  var duration: TimeInterval {
    return Date().timeIntervalSince(startTime)
  }

  private let routeProvider: RouteProvider
  private let activityRecordProvider: ActivityRecordProvider

  let route: Variable<TripRoute> = Variable(TripRoute(points: []))
  let activities: Variable<TripActivities> = Variable(TripActivities(records: []))

  private var disposeBag = DisposeBag()

  init(routeProvider: RouteProvider, activityRecordProvider: ActivityRecordProvider) {
    self.routeProvider = routeProvider
    self.activityRecordProvider = activityRecordProvider
  }

  deinit {
    stop()
  }

  func start(withRoute route: TripRoute? = nil, withActivities activities: TripActivities? = nil) {
    if let route = route {
      self.route.value = route
    }
    if let activities = activities {
      self.activities.value = activities
    }
    queryActivities()
    routeProvider.start(location: self.route.value.points.last)
    routeProvider.locationData
      .bind { [weak self] location in
        self?.route.value.points.append(location)
        SetSDK.instance.notifier.displayNotification(body: "Distance: \(String(describing: self?.distance))")
        self?.queryActivities()
      }
      .disposed(by: disposeBag)
  }

  func stop() {
    routeProvider.stop()
    route.value.points.removeAll()
    activities.value.records.removeAll()
    disposeBag = DisposeBag()
  }

  private func queryActivities() {
    guard let startDate = route.value.points.last?.location.timestamp else { return }
    activityRecordProvider.queryActivityStarting(from: startDate, to: Date()) { [weak self] activities in
      self?.activities.value.records.append(contentsOf: activities)
      SetSDK.instance.notifier.displayNotification(title: "Updated Activities", body: "Primary mode: \(String(describing: self?.pimaryMode))")
    }
  }
}
