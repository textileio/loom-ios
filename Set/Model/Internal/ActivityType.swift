import Foundation

internal enum ActivityType: Int, Codable {
  case unknown = -1
  case stationary = 0
  case walking = 1
  case running = 2
  case automotive = 3
  case cycling = 4

  static func from(int: Int) -> ActivityType {
    switch int {
    case 0: return .stationary
    case 1: return .walking
    case 2: return .running
    case 3: return .automotive
    case 4: return .cycling
    default: return .unknown
    }
  }

  static func pimaryMode(activities: [ActivityRecord]) -> ActivityType {
    let results = activities
      .filter { $0.hasKnownType }
      .enumerated()
      .reduce([ActivityType : TimeInterval]()) { results, offsetAndElement in
        var results = results
        let nextOffset = offsetAndElement.offset + 1
        // FIXME: The last activity duration is calculated relative to the current time. Since
        // there can be a delay in queried motion activity data, this could mean that the activity
        // of the last logged ActivityRecord is getting too much duration.
        // Issue #172
        let nextActivityRecordStartDate = activities[safe: nextOffset]?.timestamp ?? now
        let duration = nextActivityRecordStartDate.timeIntervalSince(offsetAndElement.element.timestamp)
        let currentDuration = results[offsetAndElement.element.activity] ?? 0
        results[offsetAndElement.element.activity] = currentDuration + duration
        return results
      }
    let maxItem = results.max { left, right -> Bool in
      if left.value == right.value {
        return left.key.rawValue < right.key.rawValue
      } else {
        return left.value < right.value
      }
    }
    return maxItem?.key ?? .unknown
  }

}
