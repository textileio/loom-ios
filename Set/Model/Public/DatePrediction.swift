import Foundation

public struct DatePrediction: Codable {
  public let date: Date
  public var confidence: Double
  public let window: TimeInterval

  public var windowStart: Date {
    return date - window / 2.0
  }

  public var windowEnd: Date {
    return date + window / 2.0
  }

  init(_ date: Date, window: TimeInterval = 0.0, confidence: Double = 1.0) {
    self.date = date
    self.window = window
    self.confidence = confidence
  }
}

extension DatePrediction: Equatable {
  public static func ==(lhs: DatePrediction, rhs: DatePrediction) -> Bool {
    return lhs.date == rhs.date
      && lhs.confidence == rhs.confidence
      && lhs.window == rhs.window
  }
}
