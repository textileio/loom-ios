import Foundation
import RxSwift

class SyncedActivityRecordProvider: ActivityRecordProvider {

  var activityRecords: [ActivityRecord] = []

  lazy private(set) var updates: Observable<[ActivityRecord]> = self.updatesSubject.asObservable()
  let updatesSubject = PublishSubject<[ActivityRecord]>()

  var apiClient: SetAPIClient!

  private let launchDate = now

  private let disposeBag = DisposeBag()

  func update() {
//    query()
  }

  func queryActivityStarting(from start: Date, to end: Date, forceUpdate: Bool, withHandler handler: @escaping (ArraySlice<ActivityRecord>) -> Void) {
    if forceUpdate {
      query() { [unowned self] in
        handler(self.getResults(from: start, to: end))
      }
    } else {
      handler(getResults(from: start, to: end))
    }
  }

  private func query(completion: (() -> Void)? = nil) {
    let start = self.activityRecords.last?.timestamp.addingTimeInterval(1) ?? launchDate
    apiClient.getSyncedActivities(start: start, stop: now)
      .bind { [weak self] activityRecords in
        self?.updatesSubject.onNext(activityRecords)
        self?.activityRecords.append(contentsOf: activityRecords)
        completion?()
      }
      .disposed(by: disposeBag)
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
}
