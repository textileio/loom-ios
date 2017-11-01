import Foundation
import CoreLocation

internal protocol CurrentPlaceProvider {
  var place: CurrentPlace { get }
}

internal struct CurrentPlace {
  let id: String
  let start: Date
  let duration: TimeInterval
  let location: CLLocationCoordinate2D?
  let labels: [String]

  init(id: String, start: Date, duration: TimeInterval = 0, location: CLLocationCoordinate2D? = nil, labels: [String] = []) {
    self.id = id
    self.start = start
    self.duration = duration
    self.location = location
    self.labels = labels
  }
}
