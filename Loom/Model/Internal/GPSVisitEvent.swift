import CoreLocation

internal struct GPSVisitEvent: CustomStringConvertible {

  let action: VisitAction
  let coordinate: CLLocationCoordinate2D
  let horizontalAccuracy: CLLocationAccuracy

  var description: String {
    return "\(String(describing: action)), acc: \(horizontalAccuracy)"
  }
}

extension GPSVisitEvent {

  init?(json: [String: Any]?) {
    guard let json = json,
          let action = json["action"] as? [String: Any],
          let eventType = action["type"] as? String,
          let primaryTimestamp = Date.fromJSON(value: action["primary_timestamp"]),
          let coordinates = json["coordinate"] as? [Double],
          let longitude = coordinates[safe: 0],
          let latitude = coordinates[safe: 1],
          let horizontalAccuracy = json["horizontal_accuracy"] as? Double else {
      return nil
    }
    let secondaryTimestamp = Date.fromJSON(value: action["secondary_timestamp"])
    switch eventType {
    case "arrive":
      self.action = .arrive(time: primaryTimestamp)
    case "depart":
      self.action = .depart(arrivalTime: secondaryTimestamp, departureTime: primaryTimestamp)
    default:
      return nil
    }
    self.coordinate = CLLocationCoordinate2D(latitude: latitude, longitude: longitude)
    self.horizontalAccuracy = horizontalAccuracy
  }
}
