import Foundation
import CoreLocation

public struct SetPlace {
  public let id: String
  public let location: CLLocationCoordinate2D
  public let label: String?

  init(id: String, location: CLLocationCoordinate2D, label: String? = nil) {
    self.id = id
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
  public let id: String
  public let start: SetPlace
  public let startTime: Date
  public let end: SetPlace
  public let endTime: Date
  public let mode: SetTripMode

  init(id: String, start: SetPlace, startTime: Date, end: SetPlace, endTime: Date, mode: SetTripMode) {
    self.id = id
    self.start = start
    self.startTime = startTime
    self.end = end
    self.endTime = endTime
    self.mode = mode
  }
}

public struct SetTimePrediction {
  public let date: Date
  public var confidence: Double
  public let window: TimeInterval

  public var windowStart: Date {
    get {
      return date - window / 2.0
    }
  }
  
  public var windowEnd: Date {
    get {
      return date + window / 2.0
    }
  }

  init(_ date: Date, window: TimeInterval = 0.0, confidence: Double = 1.0) {
    self.date = date
    self.window = window
    self.confidence = confidence
  }
}

public enum SetBounds {
  case unknown
  case past(start: Date, end: Date)
  case current(start: Date, end: SetTimePrediction)
  case future(start: SetTimePrediction, end: SetTimePrediction)

  public var duration: TimeInterval {
    switch self {
    case .unknown:
      return 0
    case let .past(start, end):
      return end.timeIntervalSince1970 - start.timeIntervalSince1970
    case let .current(start, end):
      return end.date.timeIntervalSince1970 - start.timeIntervalSince1970
    case let .future(start, end):
      return end.date.timeIntervalSince1970 - start.date.timeIntervalSince1970
    }
  }

  public var rawBounds: (start: Date, end: Date) {
    switch self {
    case .unknown:
      return (Date(timeIntervalSince1970: 0.0), Date(timeIntervalSince1970: 0.0))
    case let .past(start, end):
      return (start, end)
    case let .current(start, end):
      return (start, end.date)
    case let .future(start, end):
      return (start.date, end.date)
    }
  }
}

public enum SetState {
  case unknown
  case place(place: SetPlace, bounds: SetBounds, confidence: Double)
  case trip(trip: SetTrip, bounds: SetBounds, confidence: Double)

  public var id: String {
    switch self {
    case .unknown:
      return ""
    case let .place(place, _, _):
      return place.id
    case let .trip(trip, _, _):
      return trip.id
    }
  }

  public var bounds: SetBounds {
    switch self {
    case .unknown:
      return .unknown
    case let .place(_, bounds, _):
      return bounds
    case let .trip(_, bounds, _):
      return bounds
    }
  }

  public var confidence: Double {
    switch self {
    case .unknown:
      return 0
    case let .place(_, _, confidence):
      return confidence
    case let .trip(_, _, confidence):
      return confidence
    }
  }

  public func update(bounds newBounds: SetBounds) -> SetState {
    switch self {
    case .unknown:
      return SetState.unknown
    case let .place(place, _, confidence):
      return SetState.place(place: place, bounds: newBounds, confidence: confidence)
    case let .trip(trip, _, confidence):
      return SetState.trip(trip: trip, bounds: newBounds, confidence: confidence)
    }
  }
}

public enum SetNextDepth: Int {
  case one = 1, two, three, four, five
}

/// Subscription method for user departure to known locations and stopovers
///
/// .home, .any 
public enum SetPlaceType {
  case home
  case any
}

public enum SetEventType {
  case arrive
  case depart
}

public struct SetStateEvent {
  public let id: String
  public let location: CLLocationCoordinate2D
  public let date: Date
  public let eventType: SetEventType
  public let label: String?

  init(id: String, location: CLLocationCoordinate2D, date: Date, eventType: SetEventType, label: String? = nil) {
    self.id = id
    self.location = location
    self.date = date
    self.eventType = eventType
    self.label = label
  }
}
