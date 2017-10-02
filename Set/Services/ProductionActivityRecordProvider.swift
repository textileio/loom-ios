import Foundation
import CoreMotion

internal final class ProductionActivityRecordProvider: ActivityRecordProvider {

  var activityRecords: [ActivityRecord] = []

  lazy private(set) var updates: Observable<[ActivityRecord]> = self.updatesSubject.asObservable()

  private let updatesSubject = PublishSubject<[ActivityRecord]>()

  private let activityManager = CMMotionActivityManager()

  private let semaphore = DispatchSemaphore(value: 0)
  private let dispatchQueue = DispatchQueue(label: "ActivitiesDispatchQueue")
  private let resultsHanderQueue: OperationQueue = {
    let queue = OperationQueue()
    queue.name = "ActivitiesOperationQueue"
    queue.maxConcurrentOperationCount = 1
    queue.qualityOfService = .default
    return queue
  }()

  private let keepInterval: TimeInterval = -60 * 60 * 24

  private let launchDate = now

  func update() {
    query()
  }

  func queryActivityStarting(from start: Date, to end: Date, forceUpdate: Bool = false, withHandler handler: @escaping (ArraySlice<ActivityRecord>) -> Void) {
    if forceUpdate {
      query { [unowned self] in
        handler(self.getResults(from: start, to: end))
      }
    } else {
      handler(getResults(from: start, to: end))
    }
  }

  private func getResults(from start: Date, to end: Date) -> ArraySlice<ActivityRecord> {
    guard start <= end else {
      return []
    }
    guard let startIndex: Int = self.activityRecords.index(where: { record in
      record.timestamp >= start
    }) else {
      return []
    }
    let endIndex: Int = self.activityRecords.index(where: { record in
      record.timestamp > end
    }) ?? self.activityRecords.count - 1

    let endRecord = activityRecords[endIndex]
    if end >= endRecord.timestamp {
      return self.activityRecords[startIndex...endIndex]
    } else {
      return self.activityRecords[startIndex..<endIndex]
    }
  }

  private func query(completion: (() -> Void)? = nil) {
    guard SetSDK.instance.latestUserInfo.value.motionActivityEnabled else {
      completion?()
      return
    }
    dispatchQueue.async { [unowned self] in
      let start = self.activityRecords.last?.timestamp.addingTimeInterval(1) ?? self.launchDate
      let end = now
      self.activityManager.queryActivityStarting(from: start, to: end, to: self.resultsHanderQueue) { activities, error in
        defer {
          self.semaphore.signal()
        }
        guard error == nil, let activities = activities else { return }
        let newActivities = activities.map { $0.toActivityRecord() }
        self.updatesSubject.onNext(newActivities)
        self.activityRecords.append(contentsOf: newActivities)
        self.purge()
      }
      self.semaphore.wait()
      completion?()
    }
  }

  private func purge() {
    guard let index: Int = activityRecords.index(where: { record in
      record.timestamp >= now.addingTimeInterval(keepInterval)
    }) else {
      return
    }
    activityRecords.removeSubrange(0..<index)
  }
}

internal extension CMMotionActivity {
  func toActivityRecord() -> ActivityRecord {
    return ActivityRecord(
      stationary: stationary,
      walking: walking,
      running: running,
      automotive: automotive,
      cycling: cycling,
      unknown: unknown,
      timestamp: startDate,
      confidence: confidence
    )
  }
}
