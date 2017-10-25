import CoreLocation

internal struct GPSVisitEvent: CustomStringConvertible {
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
