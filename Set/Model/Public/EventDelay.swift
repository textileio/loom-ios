public enum EventDelay: TimeInterval, Codable {
  case fiveSeconds = 5
  case fifteenSeconds = 15
  case thirtySeconds = 30
  case oneMinute = 60
  case fiveMinutes = 300
  case fifteenMinutes = 900
  case thirtyMinutes = 1800
  case oneHour = 3600

  static func nearestCeil(toDelay delay: TimeInterval) -> EventDelay {
    if delay <= 5 {
      return .fiveSeconds
    }
    if delay <= 15 {
      return .fifteenSeconds
    }
    if delay <= 30 {
      return .thirtySeconds
    }
    if delay <= 60 {
      return .oneMinute
    }
    if delay <= 300 {
      return .fiveMinutes
    }
    if delay <= 900 {
      return .fifteenMinutes
    }
    if delay <= 1800 {
      return .thirtyMinutes
    }
    return .oneHour
  }
}

extension EventDelay: Equatable { }
