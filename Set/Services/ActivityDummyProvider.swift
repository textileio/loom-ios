import Foundation
import RxSwift
import CoreLocation

class ActivityDummyProvider: ActivityRecordProvider {

    private var activityRecords: [ActivityRecord]

    init(activityRecords: [ActivityRecord]) {
        self.activityRecords = activityRecords
    }

    /// A stream of ActivityRecord updates, can be used for persistence
    lazy private(set) var updates: Observable<[ActivityRecord]> = PublishSubject<[ActivityRecord]>().asObservable()

    /// Called externally to force an update to the internal cache of ActivityRecords that can be queried.
    /// Any new records will be sent on the updates Observable.
    func update() {
        // Do nothing!
    }

    /// Retrieve a list of ActivityRecords for the provided time range
    ///
    /// - Parameters:
    ///   - start: Begin time of the query time range
    ///   - end: End time of the query time range, must be greater than start
    ///   - handler: A closure that will be called with the query results. This handler may be called on a background thread, so you may have to dispatch your code to the appropriate thread.
  func queryActivityStarting(from start: Date, to end: Date, forceUpdate: Bool, withHandler handler: @escaping (ArraySlice<ActivityRecord>) -> Void) {
        handler([])
        return
    }
}
