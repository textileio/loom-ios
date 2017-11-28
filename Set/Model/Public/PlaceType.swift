import CoreLocation

public enum PlaceType {
  case home
  case work
  case any
  case labeled(_: String)
  case location(_: CLLocation)
}

extension PlaceType: Equatable {
  public static func ==(lhs: PlaceType, rhs: PlaceType) -> Bool {
    switch (lhs, rhs) {
    case (.home, .home):
      return true
    case (.work, .work):
      return true
    case (.any, .any):
      return true
    case (.labeled(let lLabel), .labeled(let rLabel)):
      return lLabel == rLabel
    case (.location(let lLocation), .location(let rLocation)):
      return lLocation == rLocation
    default:
      return false
    }
  }
}

extension PlaceType: Codable {

  enum Keys: String, CodingKey {
    case type
    case label
    case location
  }

  enum Types: String, Codable {
    case home
    case work
    case any
    case labeled
    case location
  }

  public init(from decoder: Decoder) throws {
    let container = try decoder.container(keyedBy: Keys.self)
    let type = try container.decode(Types.self, forKey: .type)
    switch type {
    case .home:
      self = .home
    case .work:
      self = .work
    case .any:
      self = .any
    case .labeled:
      self = .labeled(try container.decode(String.self, forKey: .label))
    case .location:
      let locationData = try container.decode(Data.self, forKey: .location)
      guard let location = NSKeyedUnarchiver.unarchiveObject(with: locationData) as? CLLocation else {
        throw SetError.jsonDecodingError
      }
      self = .location(location)
    }
  }

  public func encode(to encoder: Encoder) throws {
    var container = encoder.container(keyedBy: Keys.self)
    switch self {
    case .home:
      try container.encode(Types.home, forKey: .type)
    case .work:
      try container.encode(Types.work, forKey: .type)
    case .any:
      try container.encode(Types.any, forKey: .type)
    case .labeled(let label):
      try container.encode(Types.labeled, forKey: .type)
      try container.encode(label, forKey: .label)
    case .location(let location):
      try container.encode(Types.location, forKey: .type)
      try container.encode(NSKeyedArchiver.archivedData(withRootObject: location), forKey: .location)
    }
  }
}
