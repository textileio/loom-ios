import Foundation
import CoreMotion

internal final class ActivityRecordsProvider: Provider {
  typealias T = [ActivityRecord]

  private let activityManager = CMMotionActivityManager()
  private let launchDate = now

  private(set) var activityRecords: [ActivityRecord] = []

  init() {}

  func getLatest(completion: @escaping ([ActivityRecord]?) -> Void) {
    query {
      completion(self.activityRecords)
    }
  }

  private func query(completion: @escaping () -> Void) {
    let start = activityRecords.last?.timestamp.addingTimeInterval(1) ?? launchDate
    let end = now
    activityManager.queryActivityStarting(from: start, to: end, to: OperationQueue.main) { activities, error in
      guard error == nil, let activities = activities else {
        return
      }
      let newActivities = activities.map { $0.toActivityRecord() }
      self.activityRecords = newActivities
      completion()
    }
  }
}
