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

  func toPoint() -> GPSPoint {
    switch action {
    case .arrive(let time):
      let location = CLLocation(coordinate: coordinate,
                                altitude: 0,
                                horizontalAccuracy: horizontalAccuracy,
                                verticalAccuracy: 0,
                                timestamp: time)
      return GPSPoint(type: .arrival, location: location)
    case .depart(let arrivalTime, let departureTime):
      let location = CLLocation(coordinate: coordinate,
                                altitude: 0,
                                horizontalAccuracy: horizontalAccuracy,
                                verticalAccuracy: 0,
                                timestamp: departureTime)
      return GPSPoint(type: .departure, location: location, secondaryTimestamp: arrivalTime)
    }
  }
}
