import CoreMotion
import RxSwift

extension CMMotionActivityManager: ActivityRecordProvider {

  func update() -> Observable<[ActivityRecord]> {
    return Observable.just([])
  }

  func queryActivityStarting(from start: Date, to end: Date, to queue: OperationQueue, withHandler handler: @escaping ([ActivityRecord]) -> Void) {
    guard CMMotionActivityManager.isActivityAvailable() else { return }
    queryActivityStarting(from: start, to: end, to: queue) { activities, error in
      guard error == nil, let activities = activities else {
        handler([])
        return
      }
      let activityRecords = activities
        .map { $0.toActivityRecord() }
      handler(activityRecords)
    }
  }
}

extension CMMotionActivity {
  func toActivityRecord() -> ActivityRecord {
    return ActivityRecord(
      stationary: stationary,
      walking: walking,
      running: running,
      automotive: automotive,
      cycling: cycling,
      unknown: unknown,
      startDate: startDate,
      confidence: confidence
    )
  }
}
