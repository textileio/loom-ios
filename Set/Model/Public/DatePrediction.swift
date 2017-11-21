public struct DatePrediction {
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
