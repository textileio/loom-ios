public struct EventPrediction {
  public var events: [String]
  public var confidence: Double

  public func description() -> String {
    return events.joined(separator: " and ")
  }
}
