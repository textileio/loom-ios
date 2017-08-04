import Foundation
import CoreMotion
import RxSwift

class ProductionActivityRecordProvider: ActivityRecordProvider {

  var updates: Observable<[ActivityRecord]> = Observable.just([])

  private let activityManager = CMMotionActivityManager()
  private var activityRecords: [ActivityRecord]

  private lazy var dispatchQueue: DispatchQueue = {
    let queue = DispatchQueue(label: "ActivitiesDispatchQueue")
    return queue
  }()

  private lazy var queryScheduler: SerialDispatchQueueScheduler = SerialDispatchQueueScheduler(internalSerialQueueName: "ActivitiesQueryScheduler")

  private lazy var resultsHanderQueue: OperationQueue = {
    let queue = OperationQueue()
    queue.name = "ActivitiesOperationQueue"
    queue.maxConcurrentOperationCount = 1
//    queue.underlyingQueue = self.dispatchQueue
    queue.qualityOfService = .background
    return queue
  }()

  init(activityRecords: [ActivityRecord]) {
    self.activityRecords = activityRecords
  }

  func update() {
    
  }

  func handle() -> Observable<[ActivityRecord]> {
    return self.query()
      .observeOn(queryScheduler)
      .flatMap { [unowned self] results in
        return self.updateActivities(withResults: results)
      }
      .subscribeOn(queryScheduler)
  }

  func handleJobA(input: String) -> Observable<String> {
    return Observable.create { observer in
      print("start job a")
      sleep(3)
      observer.onNext(input)
      print("complete job a")
      observer.onCompleted()
      return Disposables.create()
      }.subscribeOn(queryScheduler)
  }

  func handleJobB(input: String) -> Observable<String> {
    return Observable.create { observer in
      print("start job b")
      sleep(3)
      observer.onNext(input)
      print("complete job b")
      observer.onCompleted()
      return Disposables.create()
      }.subscribeOn(queryScheduler)
  }

  func query() -> Observable<[ActivityRecord]> {
    return Observable.create { [weak self] observer in
      print("start query")
      guard let `self` = self else { return Disposables.create() }
      self.activityManager.queryActivityStarting(from: Date().addingTimeInterval(-60*60), to: Date(), to: self.resultsHanderQueue, withHandler: { activities, error in
        if let error = error {
          observer.onError(error)
          return
        }
        let activities: [ActivityRecord] = activities?.map { $0.toActivityRecord() } ?? []
        observer.onNext(activities)
        print("complete query")
        observer.onCompleted()
      })
      return Disposables.create()
    }
  }

  func updateActivities(withResults results: [ActivityRecord]) -> Observable<[ActivityRecord]> {
    return Observable.create { [weak self] observer in
      print("start update")
      self?.activityRecords.append(contentsOf: results)
      observer.onNext(results)
      print("complete update")
      observer.onCompleted()
      return Disposables.create()
    }
  }


  func dates() -> Observable<(Date, Date)> {
    return Observable.deferred { [weak self] () -> Observable<(Date, Date)> in
      let start = self?.activityRecords.last?.startDate.addingTimeInterval(1) ?? Date().addingTimeInterval(-60*60*24)
      return Observable.just((start, Date()))
    }
    .subscribeOn(queryScheduler)
  }

  func queryActivityStarting(from start: Date, to end: Date, to queue: OperationQueue, withHandler handler: @escaping ([ActivityRecord]) -> Void) {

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
