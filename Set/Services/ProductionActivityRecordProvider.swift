import Foundation
import CoreMotion

class ProductionActivityRecordProvider: ActivityRecordProvider {

  private let activityManager = CMMotionActivityManager()

  init() {
//    guard CMMotionActivityManager.isActivityAvailable() else { return }
//    activityManager.queryActivityStarting(from: location.timestamp, to: Date(), to: OperationQueue.main) { [weak self] activities in
//      self?.activities.append(contentsOf: activities)
//    }
  }

  func queryActivityStarting(from start: Date, to end: Date, to queue: OperationQueue, withHandler handler: @escaping ([ActivityRecord]) -> Void) {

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
