import Foundation
import CoreLocation

internal protocol CurrentTripProvider {
  var trip: CurrentTrip { get }
}

internal struct CurrentTrip {
  let startId: String
  let start: Date
  let duration: TimeInterval
  let distance: CLLocationDistance?
  let mode: TripMode?
  let startLocation: CLLocationCoordinate2D?
  let startLabel: String?

  init(startId: String, start: Date, duration: TimeInterval, distance: CLLocationDistance? = nil, mode: TripMode? = nil, startLocation: CLLocationCoordinate2D? = nil, startLabel: String? = nil) {
    self.startId = startId
    self.start = start
    self.duration = duration
    self.distance = distance
    self.mode = mode
    self.startLocation = startLocation
    self.startLabel = startLabel
  }
}
