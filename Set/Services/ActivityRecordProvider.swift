import Foundation

protocol ActivityRecordProvider {
  func queryActivityStarting(from start: Date, to end: Date, to queue: OperationQueue, withHandler handler: @escaping ([ActivityRecord]) -> Void)
}
