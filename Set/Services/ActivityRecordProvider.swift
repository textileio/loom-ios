import Foundation
import RxSwift
import CoreMotion

internal struct ActivityRecord: Sketchable {

  static func ==(lhs: ActivityRecord, rhs: ActivityRecord) -> Bool {
    return lhs.id == rhs.id
  }

  static func !=(lhs: ActivityRecord, rhs: ActivityRecord) -> Bool {
    return !(lhs.id == rhs.id)
  }

  let id: String
  let stationary: Bool
  let walking: Bool
  let running: Bool
  let automotive: Bool
  let cycling: Bool
  let unknown: Bool
  let timestamp: Date
  let confidence: CMMotionActivityConfidence
  let onRoute: Bool
  let synced: Bool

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

  var hasKnownType: Bool {
    return !unknown && ( stationary || walking || running || automotive || cycling )
  }

  var hashValue: Int {
    return id.hashValue
  }

  init(id: String = UUID().uuidString, stationary: Bool, walking: Bool, running: Bool, automotive: Bool, cycling: Bool, unknown: Bool, timestamp: Date, confidence: CMMotionActivityConfidence, onRoute: Bool = false, synced: Bool = false) {
    self.id = id
    self.stationary = stationary
    self.walking = walking
    self.running = running
    self.automotive = automotive
    self.cycling = cycling
    self.unknown = unknown
    self.timestamp = timestamp
    self.confidence = confidence
    self.onRoute = onRoute
    self.synced = synced
  }

  func update(onRoute: Bool? = nil, synced: Bool? = nil) -> ActivityRecord {
    return ActivityRecord(id: id, stationary: stationary, walking: walking, running: running, automotive: automotive, cycling: cycling, unknown: unknown, timestamp: timestamp, confidence: confidence, onRoute: onRoute ?? self.onRoute, synced: synced ?? self.synced)
  }
}

internal protocol ActivityRecordProvider: Updatable {
  /// The cache of Activity records that can be set to reflect persisted data
  var activityRecords: [ActivityRecord] { get set }

  /// A stream of ActivityRecord updates, can be used for persistence, possibly fulfilling subscriptions on a background thread
  var updates: Observable<[ActivityRecord]> { get }

  /// Called externally to force an update to the internal cache of ActivityRecords that can be queried.
  /// Any new records will be sent on the updates Observable.
  func update()

  /// Retreive a list of ActivityRecords for the provided time range
  ///
  /// - Parameters:
  ///   - start: Begin time of the query time range
  ///   - end: End time of the query time range, must be greater than start
  ///   - forceUpdate: Whether or not to force an update from the underlying data source before fulfilling the query
  ///   - handler: A closure that will be called with the query results. This handler may be called on a background thread, so you may have to dispatch your code to the appropriate thread.
  func queryActivityStarting(from start: Date, to end: Date, forceUpdate: Bool, withHandler handler: @escaping (ArraySlice<ActivityRecord>) -> Void)
}
