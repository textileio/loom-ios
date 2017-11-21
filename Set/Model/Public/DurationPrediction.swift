public enum DurationPrediction: TimeInterval {
  case verySoon = 60
  case fiveMinutes = 300
  case fifteenMinutes = 900
  case thirtyMinutes = 1800
  case oneHour = 3600
  case fourHours = 14400
  case eightHours = 28800
  case sixteenHours = 57600
  case oneDay = 86400
  case veryLongTime = 604800 // 1 week

  public func description() -> String {
    switch self {
    case .verySoon:
      return "1 minute"
    case .fiveMinutes:
      return "5 minutes"
    case .fifteenMinutes:
      return "15 minutes"
    case .thirtyMinutes:
      return "30 minutes"
    case .oneHour:
      return "one hour"
    case .fourHours:
      return "4 hours"
    case .eightHours:
      return "8 hours"
    case .sixteenHours:
      return "16 hours"
    case .oneDay:
      return "a day"
    case .veryLongTime:
      return "a week"
    }
  }
}
