import CoreLocation

internal struct GPSPoint {
  let timestamp: Date
  let location: CLLocation
  let floor: Int?

  init(timestamp: Date = now, location: CLLocation, floor: Int? = nil) {
    self.timestamp = timestamp
    self.location = location
    self.floor = floor
  }
}

extension GPSPoint: Equatable {
  static func ==(lhs: GPSPoint, rhs: GPSPoint) -> Bool {
    return lhs.timestamp == rhs.timestamp && lhs.location == rhs.location && lhs.floor == rhs.floor
  }
}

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

extension GPSPoint {

  init?(json: [String: Any]?) {
    guard let json = json,
          let timestamp = json["timestamp"] as? Int,
          let location = json["location"] as? [String: Any] else {
      return nil
    }
    self.timestamp = Date(millisecondsSince1970: timestamp)
    guard let _timestamp = location["timestamp"] as? Int,
          let coordinates = location["location"] as? [Double],
          let longitude = coordinates[safe: 0],
          let latitude = coordinates[safe: 1],
          let altitude = location["altitude"] as? Double,
          let speed = location["speed"] as? Double,
          let course = location["course"] as? Double,
          let horizontalAccuracy = location["horizontal_accuracy"] as? Double,
          let verticalAccuracy = location["vertical_accuracy"] as? Double else {
      return nil
    }
    let coordinate = CLLocationCoordinate2D(latitude: latitude, longitude: longitude)
    self.location = CLLocation(coordinate: coordinate,
                               altitude: altitude,
                               horizontalAccuracy: horizontalAccuracy,
                               verticalAccuracy: verticalAccuracy,
                               course: course,
                               speed: speed,
                               timestamp: Date(millisecondsSince1970: _timestamp))
    self.floor = location["floor"] as? Int
  }
}
