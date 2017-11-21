import Foundation
import CoreMotion

internal struct ActivityRecord {
  let stationary: Bool
  let walking: Bool
  let running: Bool
  let automotive: Bool
  let cycling: Bool
  let unknown: Bool
  let timestamp: Date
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

  var hasKnownType: Bool {
    return !unknown && ( stationary || walking || running || automotive || cycling )
  }

  init(stationary: Bool, walking: Bool, running: Bool, automotive: Bool, cycling: Bool, unknown: Bool, timestamp: Date, confidence: CMMotionActivityConfidence) {
    self.stationary = stationary
    self.walking = walking
    self.running = running
    self.automotive = automotive
    self.cycling = cycling
    self.unknown = unknown
    self.timestamp = timestamp
    self.confidence = confidence
  }

  func compact() -> [Int] {
    return [
      self.stationary ? 1 : 0,
      self.walking ? 1 : 0,
      self.running ? 1 : 0,
      self.automotive ? 1 : 0,
      self.cycling ? 1 : 0,
      self.unknown ? 1 : 0
    ]
  }
}

extension ActivityRecord {

  init?(json: [String: Any]?) {
    guard let json = json,
          let timestamp = json["timestamp"] as? Int,
          let confidenceRaw = json["confidence"] as? Int,
          let confidence = CMMotionActivityConfidence(rawValue: confidenceRaw) else {
      return nil
    }
    self.timestamp = Date(millisecondsSince1970: timestamp)
    self.confidence = confidence

    // Try to parse long-form format
    if let stationary = json["stationary"] as? Bool,
       let walking = json["walking"] as? Bool,
       let running = json["running"] as? Bool,
       let automotive = json["automotive"] as? Bool,
       let cycling = json["cycling"] as? Bool,
       let unknown = json["unknown"] as? Bool {
      self.stationary = stationary
      self.walking = walking
      self.running = running
      self.automotive = automotive
      self.cycling = cycling
      self.unknown = unknown
      return
    }

    // Try to parse compact-form format
    if let value = json["value"] as? [Int],
       let stationary = value[safe: 0],
       let walking = value[safe: 1],
       let running = value[safe: 2],
       let automotive = value[safe: 3],
       let cycling = value[safe: 4],
       let unknown = value[safe: 5] {
      self.stationary = stationary == 1 ? true : false
      self.walking = walking == 1 ? true : false
      self.running = running == 1 ? true : false
      self.automotive = automotive == 1 ? true : false
      self.cycling = cycling == 1 ? true : false
      self.unknown = unknown == 1 ? true : false
      return
    }

    return nil
  }
}

internal extension CMMotionActivity {

  func toActivityRecord() -> ActivityRecord {
    return ActivityRecord(
      stationary: stationary,
      walking: walking,
      running: running,
      automotive: automotive,
      cycling: cycling,
      unknown: unknown,
      timestamp: startDate,
      confidence: confidence
    )
  }
}
