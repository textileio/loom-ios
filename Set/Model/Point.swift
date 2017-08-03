import CoreLocation

// TODO: Review public status of this and other objects. Don't think this needs to be public.

public enum PointType: String {
  case arrival
  case departure
  case trip
  case unknown
}

public struct Point {
  let id: String
  let type: PointType
  let location: CLLocation
  let secondaryTimestamp: Date?

  init(id: String = UUID().uuidString, type: PointType, location: CLLocation, secondaryTimestamp: Date? = nil) {
    self.id = id
    self.type = type
    self.location = location
    self.secondaryTimestamp = secondaryTimestamp
  }
}
