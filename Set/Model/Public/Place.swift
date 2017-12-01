import CoreLocation

public struct Place: Codable {
  public let id: String
  public let location: CLLocationCoordinate2D?
  public let labels: [String]

  init(id: String, location: CLLocationCoordinate2D?, labels: [String] = []) {
    self.id = id
    self.location = location
    self.labels = labels
  }
}

extension Place: Equatable {
  public static func ==(lhs: Place, rhs: Place) -> Bool {
    return lhs.id == rhs.id
      && lhs.labels == rhs.labels
      && lhs.location?.latitude == rhs.location?.latitude
      && lhs.location?.longitude == rhs.location?.longitude
  }
}
