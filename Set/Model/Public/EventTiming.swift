public enum EventTiming {
  case after(delay: EventDelay)
  case upon
}

extension EventTiming: Equatable {
  public static func ==(lhs: EventTiming, rhs: EventTiming) -> Bool {
    switch (lhs, rhs) {
    case (.after(let lDelay), .after(let rDelay)):
      return lDelay == rDelay
    case (.upon, .upon):
      return true
    default:
      return false
    }
  }
}

extension EventTiming: Codable {

  enum Keys: String, CodingKey {
    case type
    case delay
  }

  enum Types: String, Codable {
    case after
    case upon
  }

  public init(from decoder: Decoder) throws {
    let container = try decoder.container(keyedBy: Keys.self)
    let type = try container.decode(Types.self, forKey: .type)
    switch type {
    case .after:
      self = .after(delay: try container.decode(EventDelay.self, forKey: .delay))
    case .upon:
      self = .upon
    }
  }

  public func encode(to encoder: Encoder) throws {
    var container = encoder.container(keyedBy: Keys.self)
    switch self {
    case .after(let delay):
      try container.encode(Types.after, forKey: .type)
      try container.encode(delay, forKey: .delay)
    case .upon:
      try container.encode(Types.upon, forKey: .type)
    }
  }
}
