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
  let startLabels: [String]
  let endId: String?
  let end: DatePrediction?
  let endLocation: CLLocationCoordinate2D?
  let endLabels: [String]?

  init(startId: String,
       start: Date,
       duration: TimeInterval,
       distance: CLLocationDistance? = nil,
       mode: TripMode? = nil,
       startLocation: CLLocationCoordinate2D? = nil,
       startLabels: [String] = [],
       endId: String? = nil,
       end: DatePrediction? = nil,
       endLocation: CLLocationCoordinate2D? = nil,
       endLabels: [String]? = nil) {
    self.startId = startId
    self.start = start
    self.duration = duration
    self.distance = distance
    self.mode = mode
    self.startLocation = startLocation
    self.startLabels = startLabels
    self.endId = endId
    self.end = end
    self.endLocation = endLocation
    self.endLabels = endLabels
  }
}
