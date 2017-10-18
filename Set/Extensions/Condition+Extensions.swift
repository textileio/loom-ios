import Foundation

extension Condition {

  internal init?(object: Any) {
    // Try to parse as string
    if let str = object as? String {
      switch str {
      case "any":
        self = .any
      case "anyTime":
        self = .anyTime
      case "normalTime":
        self = .normalTime
      case "earlierThanNormal":
        self = .earlierThanNormal
      case "laterThanNormal":
        self = .laterThanNormal
      case "anyDuration":
        self = .anyDuration
      case "normalDuration":
        self = .normalDuration
      case "longerThanNormal":
        self = .longerThanNormal
      case "anyFrequency":
        self = .anyFrequency
      case "lowFrequency":
        self = .lowFrequency
      case "mediumFrequency":
        self = .mediumFrequency
      case "highFrequency":
        self = .highFrequency
      default:
        return nil
      }
      return
    }
    // Try to parse as dictionary
    guard let dict = object as? [String: Any], dict.count > 0 else { return nil }

    let inPastInterval = TimeInterval(dict["inPastInterval"] as? Int ?? 0)
    var _type: String?
    var _count: Int?
    for (key, value) in dict {
      switch key {
      case "inPastInterval":
        continue
      default:
        _type = key
        _count = value as? Int
      }
    }

    guard let type = _type, let count = _count else { return nil }
    switch type {
    case "lessThanCount":
      self = .lessThan(count: count, inPastInterval: inPastInterval)
    case "lessThanOrEqualToCount":
      self = .lessThanOrEqualTo(count: count, inPastInterval: inPastInterval)
    case "equalToCount":
      self = .equalTo(count: count, inPastInterval: inPastInterval)
    case "greaterThanOrEqualToCount":
      self = .greaterThanOrEqualTo(count: count, inPastInterval: inPastInterval)
    case "greaterThanCount":
      self = .greaterThan(count: count, inPastInterval: inPastInterval)
    default:
      return nil
    }
  }

}
