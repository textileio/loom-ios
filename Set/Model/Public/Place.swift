import CoreLocation

public struct Place {
  public let id: String
  public let location: CLLocationCoordinate2D?
  public let labels: [String]

  init(id: String, location: CLLocationCoordinate2D?, labels: [String] = []) {
    self.id = id
    self.location = location
    self.labels = labels
  }
}

public enum PlaceType {
  case home
  case work
  case any
  case labeled(_: String)
  case location(_: CLLocation)
}

public struct Trip {
  public let id: String
  public let start: Place
  public let end: Place?
  public let distance: Double
  public let mode: TripMode
  public let labels: [String]

  init(id: String, start: Place, end: Place? = nil, distance: Double, mode: TripMode, labels: [String] = []) {
    self.id = id
    self.start = start
    self.end = end
    self.distance = distance
    self.mode = mode
    self.labels = labels
  }
}
