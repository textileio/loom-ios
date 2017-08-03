import Foundation
import CoreMotion
import RxSwift

class ProductionActivityRecordProvider: ActivityRecordProvider {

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
    queue.underlyingQueue = self.dispatchQueue
    queue.qualityOfService = .background
    return queue
  }()

  init(activityRecords: [ActivityRecord]) {
    self.activityRecords = activityRecords
  }

  func tick() -> Observable<[ActivityRecord]> {
    return self.update()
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

  func dates() -> Observable<(Date, Date)> {
    return Observable.deferred { [weak self] () -> Observable<(Date, Date)> in
      let start = self?.activityRecords.last?.startDate.addingTimeInterval(1) ?? Date().addingTimeInterval(-60*60*24)
      return Observable.just((start, Date()))
    }
    .subscribeOn(queryScheduler)
  }

  func update() -> Observable<[ActivityRecord]> {
    return Observable.create { [weak self] observer -> Disposable in
      let start = self?.activityRecords.last?.startDate.addingTimeInterval(1) ?? Date().addingTimeInterval(-60*60*24)
      let end = Date()
      print("start - \(start), end - \(end)")
      guard let `self` = self else { return Disposables.create() }
      self.activityManager.queryActivityStarting(from: start, to: end, to: self.resultsHanderQueue, withHandler: { (records: [ActivityRecord]) in
        observer.onNext(records)
        observer.onCompleted()
      })
      return Disposables.create()
    }
    .subscribeOn(queryScheduler)
//    .do(onNext: { [weak self] records in
//      self?.activityRecords.append(contentsOf: records)
//    })
  }

  func queryActivityStarting(from start: Date, to end: Date, to queue: OperationQueue, withHandler handler: @escaping ([ActivityRecord]) -> Void) {

  }
}
