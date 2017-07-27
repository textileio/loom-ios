import Foundation

struct ActivityRecord {
  let activity: SetActivityType
  let startDate: Date
}

protocol ActivityRecordProvider {
  func queryActivityStarting(from start: Date, to end: Date, to queue: OperationQueue, withHandler handler: @escaping ([ActivityRecord]) -> Void)
}
