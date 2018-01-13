import CoreLocation

extension CLLocation {
  static func ==(lhs: CLLocation, rhs: CLLocation) -> Bool {
    return lhs.timestamp == rhs.timestamp
      && lhs.distance(from: rhs) == 0
      && lhs.horizontalAccuracy == rhs.horizontalAccuracy
      && lhs.speed == rhs.speed
      && lhs.verticalAccuracy == rhs.verticalAccuracy
      && lhs.course == rhs.course
  }
}
