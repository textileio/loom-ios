import Foundation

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

extension Bounds: Equatable {
  public static func ==(lhs: Bounds, rhs: Bounds) -> Bool {
    switch (lhs, rhs) {
    case (.unknown, .unknown):
      return true
    case (.past(let lStart, let lEnd), .past(let rStart, let rEnd)):
      return lStart == rStart && lEnd == rEnd
    case (.current(let lStart, let lEnd), .current(let rStart, let rEnd)):
      return lStart == rStart && lEnd == rEnd
    case (.future(let lStart, let lEnd), .future(let rStart, let rEnd)):
      return lStart == rStart && lEnd == rEnd
    default:
      return false
    }
  }
}

extension Bounds: Codable {

  enum TypeKeys: String, Codable {
    case current
    case future
    case past
    case unknown
  }

  enum Keys: String, CodingKey {
    case type
    case start
    case end
  }

  public init(from decoder: Decoder) throws {
    let container = try decoder.container(keyedBy: Keys.self)
    let type = try container.decode(TypeKeys.self, forKey: .type)
    switch type {
    case .current:
      let start = try container.decode(Date.self, forKey: .start)
      let end = try container.decode(DatePrediction?.self, forKey: .end)
      self = .current(start: start, end: end)
    case .future:
      let start = try container.decode(DatePrediction?.self, forKey: .start)
      let end = try container.decode(DatePrediction?.self, forKey: .end)
      self = .future(start: start, end: end)
    case .past:
      let start = try container.decode(Date.self, forKey: .start)
      let end = try container.decode(Date.self, forKey: .end)
      self = .past(start: start, end: end)
    case .unknown:
      self = .unknown
    }
  }

  public func encode(to encoder: Encoder) throws {
    var container = encoder.container(keyedBy: Keys.self)
    switch self {
    case .current(let start, let end):
      try container.encode(TypeKeys.current, forKey: .type)
      try container.encode(start, forKey: .start)
      try container.encode(end, forKey: .end)
    case .future(let start, let end):
      try container.encode(TypeKeys.future, forKey: .type)
      try container.encode(start, forKey: .start)
      try container.encode(end, forKey: .end)
    case .past(let start, let end):
      try container.encode(TypeKeys.past, forKey: .type)
      try container.encode(start, forKey: .start)
      try container.encode(end, forKey: .end)
    case .unknown:
      try container.encode(TypeKeys.unknown, forKey: .type)
    }
  }

}
