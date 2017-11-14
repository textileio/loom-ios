import CoreLocation

internal struct GPSVisitEvent: CustomStringConvertible {

  static func from(wifiVisitEvent: WifiVisitEvent, cluster: Cluster) -> GPSVisitEvent {
    switch wifiVisitEvent.action {
    case .arrive(let time):
      return GPSVisitEvent(action: .arrive(time: time),
                           coordinate: CLLocationCoordinate2DMake(cluster.median[1], cluster.median[0]),
                           horizontalAccuracy: 10)
    case .depart(let arrivalTime, let departureTime):
      return GPSVisitEvent(action: .depart(arrivalTime: arrivalTime, departureTime: departureTime),
                           coordinate: CLLocationCoordinate2DMake(cluster.median[1], cluster.median[0]),
                           horizontalAccuracy: 10)
    }
  }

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
          let primaryTimestamp = (action["primary_timestamp"] as? Int).flatMap({
            Date(millisecondsSince1970: $0)
          }),
          let coordinates = json["coordinate"] as? [Double],
          let longitude = coordinates[safe: 0],
          let latitude = coordinates[safe: 1],
          let horizontalAccuracy = json["horizontal_accuracy"] as? Double else {
      return nil
    }
    let secondaryTimestamp = (action["secondary_timestamp"] as? Int).flatMap {
      Date(millisecondsSince1970: $0)
    }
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
