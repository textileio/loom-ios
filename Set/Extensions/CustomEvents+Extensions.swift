import Foundation

extension CustomEvents {

  // For now, only consider count-based and any* conditions
  func match(conditions: [Condition], forEventName event: String) -> Bool {
    guard let histogram = find(byEventName: event) else {
      return false
    }

    for condition in conditions {
      switch condition {
      case let .lessThan(count, interval):
        // We check for the number of events within the time interval since now - window
        let value = interval <= 0 ? 0 : now.addingTimeInterval(-interval).timeIntervalSince1970
        // Compute difference between total count seen so far, and total count as of window time ago
        // Not the most efficient way to query the histogram, but until we are using a proper time-series data structure
        // it'll do just fine. It's only slow for extremely long time-series.
        let sum = histogram.count - Int(round(histogram.sum(value)))
        guard sum < count else {
          return false
        }

      case let .lessThanOrEqualTo(count, interval):
        let value = interval <= 0 ? 0 : now.addingTimeInterval(-interval).timeIntervalSince1970
        let sum = histogram.count - Int(round(histogram.sum(value)))
        guard sum <= count else {
          return false
        }

      case let .equalTo(count, interval):
        let value = interval <= 0 ? 0 : now.addingTimeInterval(-interval).timeIntervalSince1970
        let sum = histogram.count - Int(round(histogram.sum(value)))
        guard sum == count else {
          return false
        }

      case let .greaterThanOrEqualTo(count, interval):
        let value = interval <= 0 ? 0 : now.addingTimeInterval(-interval).timeIntervalSince1970
        let sum = histogram.count - Int(round(histogram.sum(value)))
        guard sum >= count else {
          return false
        }

      case let .greaterThan(count, interval):
        let value = interval <= 0 ? 0 : now.addingTimeInterval(-interval).timeIntervalSince1970
        let sum = histogram.count - Int(round(histogram.sum(value)))
        guard sum > count else {
          return false
        }

      case .any, .anyTime, .anyDuration, .anyFrequency:
        continue

        // Currently, we don't match on anything other than anys and conditionals (>, <, etc)
        // This means something like .tracked(conditions: [.highFrequency]) will always return false for now...
      default:
        return false
      }
    }

    return true
  }
}
