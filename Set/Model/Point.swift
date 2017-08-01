import CoreLocation

public struct Point {
  let id: String
  let location: CLLocation

  init(id: String = UUID().uuidString, location: CLLocation) {
    self.id = id
    self.location = location
  }
}
