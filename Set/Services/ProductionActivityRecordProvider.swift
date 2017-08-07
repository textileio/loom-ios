import Foundation
import CoreMotion
import RxSwift

class ProductionActivityRecordProvider: ActivityRecordProvider {

  lazy private(set) var updates: Observable<[ActivityRecord]> = self.updatesSubject.asObservable()

  private let updatesSubject = PublishSubject<[ActivityRecord]>()

  private let activityManager = CMMotionActivityManager()
  private var activityRecords: [ActivityRecord]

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

  init(activityRecords: [ActivityRecord]) {
    self.activityRecords = activityRecords
  }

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
      record.startDate >= start
    }) else {
      return []
    }
    let endIndex: Int = self.activityRecords.index(where: { record in
      record.startDate > end
    }) ?? self.activityRecords.count - 1

    let endRecord = activityRecords[endIndex]
    if end >= endRecord.startDate {
      return self.activityRecords[startIndex...endIndex]
    } else {
      return self.activityRecords[startIndex..<endIndex]
    }
  }

  private func query(completion: (() -> Void)? = nil) {
    dispatchQueue.async { [unowned self] in
      let start = self.activityRecords.last?.startDate.addingTimeInterval(1) ?? Date().addingTimeInterval(-60*60*24)
      self.activityManager.queryActivityStarting(from: start, to: Date(), to: self.resultsHanderQueue) { activities, error in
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
      record.startDate >= Date().addingTimeInterval(keepInterval)
    }) else {
      return
    }
    activityRecords.removeSubrange(0..<index)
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
