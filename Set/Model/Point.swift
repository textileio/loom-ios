import CoreLocation

// TODO: Review public status of this and other objects. Don't think this needs to be public.

internal enum PointType: String {
  case arrival
  case departure
  case trip
  case unknown
}

internal struct Point: Sketchable {

  static func ==(lhs: Point, rhs: Point) -> Bool {
    return lhs.id == rhs.id
  }

  static func !=(lhs: Point, rhs: Point) -> Bool {
    return !(lhs.id == rhs.id)
  }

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
}
