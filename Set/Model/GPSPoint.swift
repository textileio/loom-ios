import CoreLocation

internal enum GPSPointType: String {
  case arrival
  case departure
  case trip
  case unknown
}

internal struct GPSPoint {
  let id: String
  let recordTime: Date
  let type: GPSPointType
  let location: CLLocation
  let secondaryTimestamp: Date?

  init(id: String = UUID().uuidString, recordTime: Date = now, type: GPSPointType, location: CLLocation, secondaryTimestamp: Date? = nil) {
    self.id = id
    self.recordTime = recordTime
    self.type = type
    self.location = location
    self.secondaryTimestamp = secondaryTimestamp
  }

  func toVisitsEvent() -> GPSVisitEvent? {
    let action: VisitAction
    switch type {
    case .arrival:
      action = .arrive(time: location.timestamp)
    case .departure:
      action = .depart(arrivalTime: secondaryTimestamp, departureTime: location.timestamp)
    default:
      return nil
    }
    return GPSVisitEvent(action: action, coordinate: location.coordinate, horizontalAccuracy: location.horizontalAccuracy)
  }
}

extension GPSPoint {

  init?(json: [String: Any]?) {
    guard let json = json,
          let id = json["id"] as? String,
          let recordTime = json["timestamp"] as? Int,
          let data = json["data"] as? [String: Any] else {
      return nil
    }
    self.id = id
    self.recordTime = Date(millisecondsSince1970: recordTime)
    guard let coordinates = data["location"] as? [Double],
          let typeRaw = data["type"] as? String,
          let type = GPSPointType(rawValue: typeRaw),
          let altitude = data["altitude"] as? Double,
          let horizontalAccuracy = data["horizontal_accuracy"] as? Double,
          let verticalAccuracy = data["vertical_accuracy"] as? Double,
          let course = data["course"] as? Double,
          let speed = data["speed"] as? Double,
          let timestamp = data["timestamp"] as? Int else {
      return nil
    }
    let secondaryTimestamp = (data["secondaryTimestamp"] as? Int).flatMap {
      Date(millisecondsSince1970: $0)
    }
    if type == .departure && secondaryTimestamp == nil {
      return nil
    }
    self.type = type
    self.secondaryTimestamp = secondaryTimestamp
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
