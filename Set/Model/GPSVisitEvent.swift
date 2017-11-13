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
