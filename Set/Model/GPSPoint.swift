import CoreLocation

internal struct GPSPoint {
  let recordTime: Date
  let location: CLLocation

  init(recordTime: Date = now, location: CLLocation) {
    self.recordTime = recordTime
    self.location = location
  }
}

extension GPSPoint {

  init?(json: [String: Any]?) {
    guard let json = json,
          let recordTime = json["timestamp"] as? Int,
          let data = json["data"] as? [String: Any] else {
      return nil
    }
    self.recordTime = Date(millisecondsSince1970: recordTime)
    guard let coordinates = data["location"] as? [Double],
          let altitude = data["altitude"] as? Double,
          let horizontalAccuracy = data["horizontal_accuracy"] as? Double,
          let verticalAccuracy = data["vertical_accuracy"] as? Double,
          let course = data["course"] as? Double,
          let speed = data["speed"] as? Double,
          let timestamp = data["timestamp"] as? Int else {
      return nil
    }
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
  }
}
