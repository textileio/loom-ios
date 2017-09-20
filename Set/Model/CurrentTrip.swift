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
}
