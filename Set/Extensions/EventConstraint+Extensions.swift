import Foundation

extension EventConstraint {

  internal init?(json: [String: Any]) {
    guard let count = json["count"] as? Int,
          let event = json["event"] as? String,
          let operatorString = json["operator"] as? String,
          let window = json["window"] as? Int
      else { return nil }
    switch operatorString {
    case "<":
      self = .lessThan(count: count, event: event, window: TimeInterval(window))
    case "<=":
      self = .lessThanOrEqual(count: count, event: event, window: TimeInterval(window))
    case "=":
      self = .equal(count: count, event: event, window: TimeInterval(window))
    case ">=":
      self = .greaterThanOrEqual(count: count, event: event, window: TimeInterval(window))
    case ">":
      self = .greaterThan(count: count, event: event, window: TimeInterval(window))
    default:
      return nil
    }
  }

}
