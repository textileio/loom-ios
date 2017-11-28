public enum Bounds {
  case unknown
  case past(start: Date, end: Date)
  case current(start: Date, end: DatePrediction?)
  case future(start: DatePrediction?, end: DatePrediction?)

  public var duration: TimeInterval? {
    switch self {
    case .unknown:
      return nil
    case let .past(start, end):
      return end.timeIntervalSince(start)
    case let .current(start, end):
      guard let end = end else {
        return now.timeIntervalSince(start)
      }
      return end.date.timeIntervalSince(start)
    case let .future(start, end):
      guard let start = start, let end = end else { return nil }
      return end.date.timeIntervalSince(start.date)
    }
  }

  public var rawBounds: (start: Date?, end: Date?) {
    switch self {
    case .unknown:
      return (nil, nil)
    case let .past(start, end):
      return (start, end)
    case let .current(start, end):
      return (start, end?.date)
    case let .future(start, end):
      return (start?.date, end?.date)
    }
  }
}
