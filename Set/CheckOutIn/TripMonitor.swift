import Foundation
import CoreLocation
import RxSwift

internal struct TripMonitorStartData {
  let route: [Point]
  let activities: [ActivityRecord]

  init(route: [Point] = [], activities: [ActivityRecord] = []) {
    self.route = route
    self.activities = activities
  }
}

class TripMonitor {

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
    return route.first!.location.timestamp
  }

  var duration: TimeInterval {
    return Date().timeIntervalSince(startTime)
  }

  private let routeProvider: RouteProvider
  private let activityRecordProvider: ActivityRecordProvider

  var route: [Point] = []
  private var activities: [ActivityRecord] = []

  private var disposeBag = DisposeBag()

  init(routeProvider: RouteProvider, activityRecordProvider: ActivityRecordProvider) {
    self.routeProvider = routeProvider
    self.activityRecordProvider = activityRecordProvider
  }

  deinit {
    stop()
  }

  func start(withData data: TripMonitorStartData? = nil) {
    self.route = data?.route ?? []
    self.activities = data?.activities ?? []
    queryActivities()
    routeProvider.start(location: route.last)
    routeProvider.locationData
      .bind { [weak self] location in
        self?.route.append(location)
        self?.queryActivities()
      }
      .disposed(by: disposeBag)
  }

  func stop() {
    routeProvider.stop()
    route.removeAll()
    activities.removeAll()
    disposeBag = DisposeBag()
  }

  private func queryActivities() {
    guard let startDate = route.last?.location.timestamp else { return }
    activityRecordProvider.queryActivityStarting(from: startDate, to: Date(), to: OperationQueue.main) { [weak self] activities in
      self?.activities.append(contentsOf: activities)
    }
  }
}
