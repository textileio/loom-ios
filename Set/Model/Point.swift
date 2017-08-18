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
  let onRoute: Bool
  let inSummary: Bool
  let synced: Bool

  var hashValue: Int {
    return id.hashValue
  }

  init(id: String = UUID().uuidString, recordTime: Date = now, type: PointType, location: CLLocation, secondaryTimestamp: Date? = nil, onRoute: Bool = false, inSummary: Bool = false, synced: Bool = false) {
    self.id = id
    self.recordTime = recordTime
    self.type = type
    self.location = location
    self.secondaryTimestamp = secondaryTimestamp
    self.onRoute = onRoute
    self.inSummary = inSummary
    self.synced = synced
  }

  func update(onRoute: Bool? = nil, inSummary: Bool? = nil, synced: Bool? = nil) -> Point {
    return Point(id: id, recordTime: recordTime, type: type, location: location, secondaryTimestamp: secondaryTimestamp, onRoute: onRoute ?? self.onRoute, inSummary: inSummary ?? self.inSummary, synced: synced ?? self.synced)
  }
}
