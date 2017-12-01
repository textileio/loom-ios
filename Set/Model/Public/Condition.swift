public enum Condition {
  case any
  case anyTime
  case normalTime
  case earlierThanNormal
  case laterThanNormal
  case anyDuration
  case normalDuration
  case longerThanNormal
  case anyFrequency
  case lowFrequency
  case mediumFrequency
  case highFrequency
  case lessThan(count: Int, inPastInterval: TimeInterval)
  case lessThanOrEqualTo(count: Int, inPastInterval: TimeInterval)
  case equalTo(count: Int, inPastInterval: TimeInterval)
  case greaterThanOrEqualTo(count: Int, inPastInterval: TimeInterval)
  case greaterThan(count: Int, inPastInterval: TimeInterval)
}

extension Condition: Equatable {
  public static func ==(lhs: Condition, rhs: Condition) -> Bool {
    switch (lhs, rhs) {
    case (.any, .any):
      return true
    case (.anyTime, .anyTime):
      return true
    case (.normalTime, .normalTime):
      return true
    case (.earlierThanNormal, .earlierThanNormal):
      return true
    case (.laterThanNormal, .laterThanNormal):
      return true
    case (.anyDuration, .anyDuration):
      return true
    case (.normalDuration, .normalDuration):
      return true
    case (.longerThanNormal, .longerThanNormal):
      return true
    case (.anyFrequency, .anyFrequency):
      return true
    case (.lowFrequency, .lowFrequency):
      return true
    case (.mediumFrequency, .mediumFrequency):
      return true
    case (.highFrequency, .highFrequency):
      return true
    case (.lessThan(let lCount, let lInPastInterval), .lessThan(let rCount, let rInPastInterval)):
      return lCount == rCount && lInPastInterval == rInPastInterval
    case (.lessThanOrEqualTo(let lCount, let lInPastInterval), .lessThanOrEqualTo(let rCount, let rInPastInterval)):
      return lCount == rCount && lInPastInterval == rInPastInterval
    case (.equalTo(let lCount, let lInPastInterval), .equalTo(let rCount, let rInPastInterval)):
      return lCount == rCount && lInPastInterval == rInPastInterval
    case (.greaterThanOrEqualTo(let lCount, let lInPastInterval), .greaterThanOrEqualTo(let rCount, let rInPastInterval)):
      return lCount == rCount && lInPastInterval == rInPastInterval
    case (.greaterThan(let lCount, let lInPastInterval), .greaterThan(let rCount, let rInPastInterval)):
      return lCount == rCount && lInPastInterval == rInPastInterval
    default:
      return false
    }
  }
}

extension Condition: Codable {

  enum Keys: String, CodingKey {
    case type
    case count
    case inPastInterval
  }

  enum Types: String, Codable {
    case any
    case anyTime
    case normalTime
    case earlierThanNormal
    case laterThanNormal
    case anyDuration
    case normalDuration
    case longerThanNormal
    case anyFrequency
    case lowFrequency
    case mediumFrequency
    case highFrequency
    case lessThan
    case lessThanOrEqualTo
    case equalTo
    case greaterThanOrEqualTo
    case greaterThan
  }

  public init(from decoder: Decoder) throws {
    let container = try decoder.container(keyedBy: Keys.self)
    let type = try container.decode(Types.self, forKey: .type)
    switch type {
    case .any:
      self = .any
    case .anyTime:
      self = .anyTime
    case .normalTime:
      self = .normalTime
    case .earlierThanNormal:
      self = .earlierThanNormal
    case .laterThanNormal:
      self = .laterThanNormal
    case .anyDuration:
      self = .anyDuration
    case .normalDuration:
      self = .normalDuration
    case .longerThanNormal:
      self = .longerThanNormal
    case .anyFrequency:
      self = .anyFrequency
    case .lowFrequency:
      self = .lowFrequency
    case .mediumFrequency:
      self = .mediumFrequency
    case .highFrequency:
      self = .highFrequency
    case .lessThan:
      self = .lessThan(
        count: try container.decode(Int.self, forKey: .count),
        inPastInterval: try container.decode(TimeInterval.self, forKey: .inPastInterval)
      )
    case .lessThanOrEqualTo:
      self = .lessThanOrEqualTo(
        count: try container.decode(Int.self, forKey: .count),
        inPastInterval: try container.decode(TimeInterval.self, forKey: .inPastInterval)
      )
    case .equalTo:
      self = .equalTo(
        count: try container.decode(Int.self, forKey: .count),
        inPastInterval: try container.decode(TimeInterval.self, forKey: .inPastInterval)
      )
    case .greaterThanOrEqualTo:
      self = .greaterThanOrEqualTo(
        count: try container.decode(Int.self, forKey: .count),
        inPastInterval: try container.decode(TimeInterval.self, forKey: .inPastInterval)
      )
    case .greaterThan:
      self = .greaterThan(
        count: try container.decode(Int.self, forKey: .count),
        inPastInterval: try container.decode(TimeInterval.self, forKey: .inPastInterval)
      )
    }
  }

  public func encode(to encoder: Encoder) throws {
    var container = encoder.container(keyedBy: Keys.self)
    switch self {
    case .any:
      try container.encode(Types.any, forKey: .type)
    case .anyTime:
      try container.encode(Types.anyTime, forKey: .type)
    case .normalTime:
      try container.encode(Types.normalTime, forKey: .type)
    case .earlierThanNormal:
      try container.encode(Types.earlierThanNormal, forKey: .type)
    case .laterThanNormal:
      try container.encode(Types.laterThanNormal, forKey: .type)
    case .anyDuration:
      try container.encode(Types.anyDuration, forKey: .type)
    case .normalDuration:
      try container.encode(Types.normalDuration, forKey: .type)
    case .longerThanNormal:
      try container.encode(Types.longerThanNormal, forKey: .type)
    case .anyFrequency:
      try container.encode(Types.anyFrequency, forKey: .type)
    case .lowFrequency:
      try container.encode(Types.lowFrequency, forKey: .type)
    case .mediumFrequency:
      try container.encode(Types.mediumFrequency, forKey: .type)
    case .highFrequency:
      try container.encode(Types.highFrequency, forKey: .type)
    case .lessThan(let count, let inPastInterval):
      try container.encode(Types.lessThan, forKey: .type)
      try container.encode(count, forKey: .count)
      try container.encode(inPastInterval, forKey: .inPastInterval)
    case .lessThanOrEqualTo(let count, let inPastInterval):
      try container.encode(Types.lessThanOrEqualTo, forKey: .type)
      try container.encode(count, forKey: .count)
      try container.encode(inPastInterval, forKey: .inPastInterval)
    case .equalTo(let count, let inPastInterval):
      try container.encode(Types.equalTo, forKey: .type)
      try container.encode(count, forKey: .count)
      try container.encode(inPastInterval, forKey: .inPastInterval)
    case .greaterThanOrEqualTo(let count, let inPastInterval):
      try container.encode(Types.greaterThanOrEqualTo, forKey: .type)
      try container.encode(count, forKey: .count)
      try container.encode(inPastInterval, forKey: .inPastInterval)
    case .greaterThan(let count, let inPastInterval):
      try container.encode(Types.greaterThan, forKey: .type)
      try container.encode(count, forKey: .count)
      try container.encode(inPastInterval, forKey: .inPastInterval)
    }
  }
}
