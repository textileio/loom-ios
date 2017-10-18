import CoreLocation

// TODO: Review public status of this and other objects. Don't think this needs to be public.

internal enum PointType: String {
  case arrival
  case departure
  case trip
  case unknown
}

internal struct Point {
  let id: String
  let recordTime: Date
  let type: PointType
  let location: CLLocation
  let secondaryTimestamp: Date?

  var hashValue: Int {
    return id.hashValue
  }

  init(id: String = UUID().uuidString, recordTime: Date = now, type: PointType, location: CLLocation, secondaryTimestamp: Date? = nil) {
    self.id = id
    self.recordTime = recordTime
    self.type = type
    self.location = location
    self.secondaryTimestamp = secondaryTimestamp
  }

  init?(json: [String: Any]?) {
    guard let json = json,
          let id = json["id"] as? String,
          let recordTime = json["timestamp"] as? Double,
          let data = json["data"] as? [String: Any] else {
      return nil
    }
    self.id = id
    self.recordTime = Date(millisecondsSince1970: recordTime)
    guard let coordinates = data["location"] as? [Double],
          let type = data["type"] as? String,
          let altitude = data["altitude"] as? Double,
          let horizontalAccuracy = data["horizontal_accuracy"] as? Double,
          let verticalAccuracy = data["vertical_accuracy"] as? Double,
          let course = data["course"] as? Double,
          let speed = data["speed"] as? Double,
          let timestamp = data["timestamp"] as? Double else {
      return nil
    }
    self.type = PointType(rawValue: type) ?? .unknown
    let longitude = coordinates[0]
    let latitude = coordinates[1]
    let coordinate = CLLocationCoordinate2D(latitude: latitude, longitude: longitude)
    self.location = CLLocation(coordinate: coordinate,
                               altitude: altitude,
                               horizontalAccuracy: horizontalAccuracy,
                               verticalAccuracy: verticalAccuracy,
                               course: course,
                               speed: speed,
                               timestamp: Date(millisecondsSince1970: timestamp))
    self.secondaryTimestamp = (data["secondaryTimestamp"] as? Double).flatMap {
      Date(millisecondsSince1970: $0)
    }
  }
}
