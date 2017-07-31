import Foundation
import CoreLocation
import RxSwift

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

  var route: [CLLocation] = []
  private var activities: [ActivityRecord] = []

  private var disposeBag = DisposeBag()

  init(routeProvider: RouteProvider, activityRecordProvider: ActivityRecordProvider) {
    self.routeProvider = routeProvider
    self.activityRecordProvider = activityRecordProvider
  }

  deinit {
    stop()
  }

  func start(fromRoute route: [CLLocation] = [], andActivities activities: [ActivityRecord] = []) {
    self.route = route
    self.activities = activities
    queryActivities()
    routeProvider.start(location: route.last)
    routeProvider.locationData
      .bind { [weak self] location in
        self?.route.append(location)
        SetSDK.instance.notifier.displayNotification(body: "Distance: \(String(describing: self?.distance))")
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
    guard let startDate = route.last?.timestamp else { return }
    activityRecordProvider.queryActivityStarting(from: startDate, to: Date(), to: OperationQueue.main) { [weak self] activities in
      self?.activities.append(contentsOf: activities)
      SetSDK.instance.notifier.displayNotification(title: "Updated Activities", body: "Primary mode: \(String(describing: self?.pimaryMode))")
    }
  }
}
