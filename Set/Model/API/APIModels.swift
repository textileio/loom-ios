import Foundation
import CoreLocation

public struct SetPlace {
<<<<<<< HEAD
  public let location: CLLocation // Shoould we us CLLocationCoordinate2D?
  public let label: String?
=======
  let location: CLLocationCoordinate2D
  let label: String?
>>>>>>> master

  init(location: CLLocationCoordinate2D, label: String? = nil) {
    self.location = location
    self.label = label
  }
}

public enum SetTripMode {
  case unknown
  case walking
  case running
  case biking
  case automotive
  case driving
  case bus
  case train
}

public struct SetTrip {
  public let start: SetPlace
  public let end: SetPlace
  public let mode: SetTripMode

  init(start: SetPlace, end: SetPlace, mode: SetTripMode) {
    self.start = start
    self.end = end
    self.mode = mode
  }
}

public struct SetTimePrediction {
  public let date: Date
  public let confidence: Double
  public let windowStart: Date? // If these will either be set or nil together, we should use an optional tuple
  public let windowEnd: Date? // Will these always be symmetrical around date? If so, we could provide a single TimeInterval

  init(_ date: Date, windowStart: Date? = nil, windowEnd: Date? = nil, confidence: Double) {
    self.date = date
    self.windowStart = windowStart
    self.windowEnd = windowEnd
    self.confidence = confidence
  }
}

public struct SetPlacePrediction {
  public let place: SetPlace
  public let confidence: Double

  init(_ place: SetPlace, confidence: Double) {
    self.place = place
    self.confidence = confidence
  }
}

public enum SetBounds {
  case unknown
  case past(start: Date, end: Date)
  case current(start: Date, end: SetTimePrediction)
  case future(start: SetTimePrediction, end: SetTimePrediction)
}

public enum SetState {
  case unknown
  case place(place: SetPlace, bounds: SetBounds)
  case trip(trip: SetTrip, bounds: SetBounds)
}
