import Foundation
import RxSwift
import CoreMotion

struct ActivityRecord {
  let id: String
  let stationary: Bool
  let walking: Bool
  let running: Bool
  let automotive: Bool
  let cycling: Bool
  let unknown: Bool
  let startDate: Date
  let confidence: CMMotionActivityConfidence

  var activity: ActivityType {
    if walking {
      return .walking
    } else if running {
      return .running
    } else if cycling {
      return .cycling
    } else if automotive {
      return .automotive // Should be before stationary since both may be true, i.e., let's not get stop lights
    } else if stationary {
      return .stationary
    } else {
      return .unknown
    }
  }

  init(id: String = UUID().uuidString, stationary: Bool, walking: Bool, running: Bool, automotive: Bool, cycling: Bool, unknown: Bool, startDate: Date, confidence: CMMotionActivityConfidence) {
    self.id = id
    self.stationary = stationary
    self.walking = walking
    self.running = running
    self.automotive = automotive
    self.cycling = cycling
    self.unknown = unknown
    self.startDate = startDate
    self.confidence = confidence
  }
}

protocol ActivityRecordProvider {
  var updates: Observable<[ActivityRecord]> { get }
  func update()
  func queryActivityStarting(from start: Date, to end: Date, to queue: OperationQueue, withHandler handler: @escaping ([ActivityRecord]) -> Void)
}
