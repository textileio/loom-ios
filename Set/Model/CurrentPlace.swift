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
  let label: String?
}
