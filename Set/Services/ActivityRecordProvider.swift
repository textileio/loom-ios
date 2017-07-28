import Foundation

struct ActivityRecord {
  let id: String
  let activity: ActivityType
  let startDate: Date

  init(id: String = UUID().uuidString, activity: ActivityType, startDate: Date) {
    self.id = id
    self.activity = activity
    self.startDate = startDate
  }
}

protocol ActivityRecordProvider {
  func queryActivityStarting(from start: Date, to end: Date, to queue: OperationQueue, withHandler handler: @escaping ([ActivityRecord]) -> Void)
}
