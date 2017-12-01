public enum EventType {
  case start(bounds: Bounds)
  case end(bounds: Bounds)
  case data(bounds: Bounds)

  public var bounds: Bounds {
    switch self {
    case .start(let bounds):
      return bounds
    case .end(let bounds):
      return bounds
    case .data(let bounds):
      return bounds
    }
  }

  var description: String {
    switch self {
    case .start:
      return "start"
    case .end:
      return "end"
    case .data:
      return "data"
    }
  }
}

extension EventType: Equatable {
  public static func ==(lhs: EventType, rhs: EventType) -> Bool {
    switch (lhs, rhs) {
    case (.start(let lBounds), .start(let rBounds)):
      return lBounds == rBounds
    case (.end(let lBounds), .end(let rBounds)):
      return lBounds == rBounds
    case (.data(let lBounds), .data(let rBounds)):
      return lBounds == rBounds
    default:
      return false
    }
  }
}

extension EventType: Codable {

  enum Keys: String, CodingKey {
    case type
    case bounds
  }

  enum Types: String, Codable {
    case start
    case end
    case data
  }

  public init(from decoder: Decoder) throws {
    let container = try decoder.container(keyedBy: Keys.self)
    let type = try container.decode(Types.self, forKey: .type)
    let bounds = try container.decode(Bounds.self, forKey: .bounds)
    switch type {
    case .start:
      self = .start(bounds: bounds)
    case .end:
      self = .end(bounds: bounds)
    case .data:
      self = .data(bounds: bounds)
    }
  }

  public func encode(to encoder: Encoder) throws {
    var container = encoder.container(keyedBy: Keys.self)
    switch self {
    case .start:
      try container.encode(Types.start, forKey: .type)
    case .end:
      try container.encode(Types.end, forKey: .type)
    case .data:
      try container.encode(Types.data, forKey: .type)
    }
    try container.encode(bounds, forKey: .bounds)
  }

}
