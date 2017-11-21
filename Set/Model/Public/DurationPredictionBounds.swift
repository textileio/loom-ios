public enum DurationPredictionBounds {
  case min(value: DurationPrediction, confidence: Double)
  case max(value: DurationPrediction, confidence: Double)
  case minMax(minValue: DurationPrediction, maxValue: DurationPrediction, confidence: Double)
  case exactly(value: DurationPrediction, confidence: Double)
  case none

  public func description() -> String {
    switch self {
    case let .min(value, _):
      return "at least \(value.description())"
    case let .max(value, _):
      return "less than \(value.description())"
    case let .minMax(minValue, maxValue, _):
      return "between \(minValue.description()) and \(maxValue.description())"
    case let .exactly(value, _):
      return value.description()
    case .none:
      return "unknown"
    }
  }

  public func confidence() -> Double {
    switch self {
    case let .min(_, confidence):
      return confidence
    case let .max(_, confidence):
      return confidence
    case let .minMax(_, _, confidence):
      return confidence
    case let .exactly(_, confidence):
      return confidence
    case .none:
      return 0
    }
  }
}
