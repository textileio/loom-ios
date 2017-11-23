import CoreLocation

extension GPSPoint: Codable {
  enum Keys: String, CodingKey {
    case timestamp
    case location
    case floor
  }

  init(from decoder: Decoder) throws {
    let container = try decoder.container(keyedBy: Keys.self)
    let locationData = try container.decode(Data.self, forKey: .location)
    guard let location = NSKeyedUnarchiver.unarchiveObject(with: locationData) as? CLLocation else {
      throw SetError.jsonDecodingError
    }
    self.init(
      timestamp: try container.decode(Date.self, forKey: .timestamp),
      location: location,
      floor: try container.decode(Int?.self, forKey: .floor)
    )
  }

  func encode(to encoder: Encoder) throws {
    var container = encoder.container(keyedBy: Keys.self)
    try container.encode(timestamp, forKey: .timestamp)
    try container.encode(NSKeyedArchiver.archivedData(withRootObject: location), forKey: .location)
    try container.encode(floor, forKey: .floor)
  }
}
