import Foundation
import CoreLocation
import RxSwift

internal struct TripMonitorData {
  var route: [Point]
  var activities: [ActivityRecord]

  init(route: [Point] = [], activities: [ActivityRecord] = []) {
    self.route = route
    self.activities = activities
  }
}

internal final class TripMonitor {

  var distance: CLLocationDistance {
    return data.value.route.enumerated().reduce(CLLocationDistance(0)) { distance, offsetAndElement in
      let nextOffset = UInt(offsetAndElement.offset + 1)
      guard let nextLocation = data.value.route[safe: nextOffset] else { return distance }
      return distance + offsetAndElement.element.location.distance(from: nextLocation.location)
    }
  }

  var pimaryMode: ActivityType {
    let results = data.value.activities.enumerated().reduce([ActivityType : TimeInterval]()) { results, offsetAndElement in
      var results = results
      let nextOffset = UInt(offsetAndElement.offset + 1)
      // FIXME: The last activity duration is calculated relative to the current time. Since 
      // there can be a delay in queried motion activity data, this could mean that the activity
      // of the last logged ActivityRecord is getting too much duration.
      // Issue #172
      let nextActivityRecordStartDate = data.value.activities[safe: nextOffset]?.startDate ?? Date()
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
    return data.value.route.first!.location.timestamp
  }

  var duration: TimeInterval {
    return Date().timeIntervalSince(startTime)
  }

  private let routeProvider: RouteProvider
  private let activityRecordProvider: ActivityRecordProvider

  let data: Variable<TripMonitorData> = Variable(TripMonitorData())

  private var disposeBag = DisposeBag()

  init(routeProvider: RouteProvider, activityRecordProvider: ActivityRecordProvider) {
    self.routeProvider = routeProvider
    self.activityRecordProvider = activityRecordProvider
  }

  deinit {
    stop()
  }

  func start(withData data: TripMonitorData? = nil) {
    self.data.value.route = data?.route ?? []
    self.data.value.activities = data?.activities ?? []
    queryActivities()
    routeProvider.start(location: self.data.value.route.last)
    routeProvider.locationData
      .bind { [weak self] location in
        self?.data.value.route.append(location)
        SetSDK.instance.notifier.displayNotification(body: "Distance: \(String(describing: self?.distance))")
        self?.queryActivities()
      }
      .disposed(by: disposeBag)
  }

  func stop() {
    routeProvider.stop()
    data.value.route.removeAll()
    data.value.activities.removeAll()
    disposeBag = DisposeBag()
  }

  private func queryActivities() {
    guard let startDate = data.value.route.last?.location.timestamp else { return }
    activityRecordProvider.queryActivityStarting(from: startDate, to: Date(), to: OperationQueue.main) { [weak self] activities in
      self?.data.value.activities.append(contentsOf: activities)
      SetSDK.instance.notifier.displayNotification(title: "Updated Activities", body: "Primary mode: \(String(describing: self?.pimaryMode))")
    }
  }
}
