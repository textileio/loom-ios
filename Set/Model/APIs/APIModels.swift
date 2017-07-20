import Foundation
import CoreLocation

public struct Place {
  public let id: String
  public let location: CLLocationCoordinate2D
  public let label: String?

  init(id: String, location: CLLocationCoordinate2D, label: String? = nil) {
    self.id = id
    self.location = location
    self.label = label
  }
}

public enum PlaceType {
  case home
  case work
  case any
  case location(location: CLLocation)
}

public struct Trip {
  public let id: String
  public let start: Place
  public let startTime: Date
  public let end: Place
  public let endTime: Date
  public let mode: TripMode

  init(id: String, start: Place, startTime: Date, end: Place, endTime: Date, mode: TripMode) {
    self.id = id
    self.start = start
    self.startTime = startTime
    self.end = end
    self.endTime = endTime
    self.mode = mode
  }
}

public enum TripType {
  case any
  case walking
  case running
  case cycling
  case automotive
}

public enum TripMode {
  case unknown
  case walking
  case running
  case cycling
  case automotive
}

public struct TimePrediction {
  public let date: Date
  public var confidence: Double
  public let window: TimeInterval

  public var windowStart: Date {
    return date - window / 2.0
  }
  
  public var windowEnd: Date {
    return date + window / 2.0
  }

  init(_ date: Date, window: TimeInterval = 0.0, confidence: Double = 1.0) {
    self.date = date
    self.window = window
    self.confidence = confidence
  }
}

public enum Bounds {
  case unknown
  case past(start: Date, end: Date)
  case current(start: Date, end: TimePrediction?)
  case future(start: TimePrediction?, end: TimePrediction?)

  public var duration: TimeInterval? {
    switch self {
    case .unknown:
      return 0
    case let .past(start, end):
      return end.timeIntervalSince1970 - start.timeIntervalSince1970
    case let .current(start, end):
      guard let end = end else { return nil }
      return end.date.timeIntervalSince1970 - start.timeIntervalSince1970
    case let .future(start, end):
      guard let start = start, let end = end else { return nil }
      return end.date.timeIntervalSince1970 - start.date.timeIntervalSince1970
    }
  }

  public var rawBounds: (start: Date?, end: Date?) {
    switch self {
    case .unknown:
      return (nil, nil)
    case let .past(start, end):
      return (start, end)
    case let .current(start, end):
      return (start, end?.date)
    case let .future(start, end):
      return (start?.date, end?.date)
    }
  }
}

public typealias PlaceData = (place: Place, bounds: Bounds, confidence: Double)
public typealias TripData = (trip: Trip, bounds: Bounds, confidence: Double)

public enum State {
  case unknown
  case place(data: PlaceData)
  case trip(data: TripData)
  case wifi(bounds: Bounds)
  case cell(bounds: Bounds)
  case reachable(bounds: Bounds)
  case pluggedIn(bounds: Bounds)
  case stationary(bounds: Bounds)
  case moving(bounds: Bounds)
  case walking(bounds: Bounds)
  case running(bounds: Bounds)
  case cycling(bounds: Bounds)
  case automotive(bounds: Bounds)

  public var id: String {
    switch self {
    case let .place(data):
      return data.place.id
    case let .trip(data):
      return data.trip.id
    default: return ""
    }
  }

  public var bounds: Bounds {
    switch self {
    case .unknown:
      return .unknown
    case let .place(data):
      return data.bounds
    case let .trip(data):
      return data.bounds
    case let .wifi(bounds),
         let .cell(bounds),
         let .reachable(bounds),
         let .pluggedIn(bounds),
         let .stationary(bounds),
         let .moving(bounds: bounds),
         let .walking(bounds),
         let .running(bounds),
         let .cycling(bounds),
         let .automotive(bounds):
      return bounds
    }
  }

  public var confidence: Double {
    switch self {
    case .unknown:
      return 0
    case let .place(data):
      return data.confidence
    case let .trip(data):
      return data.confidence
    default:
      return 1
    }
  }

  func update(bounds newBounds: Bounds) -> State {
    switch self {
    case .unknown:
      return .unknown
    case let .place(data):
      return .place(data: (place: data.place, bounds: newBounds, confidence: data.confidence))
    case let .trip(data):
      return .trip(data: (trip: data.trip, bounds: newBounds, confidence: data.confidence))
    case let .wifi(bounds):
      return .wifi(bounds: bounds)
    case let .cell(bounds):
      return .cell(bounds: bounds)
    case let .reachable(bounds):
      return .reachable(bounds: bounds)
    case let .pluggedIn(bounds):
      return .pluggedIn(bounds: bounds)
    case let .stationary(bounds):
      return .stationary(bounds: bounds)
    case let .moving(bounds):
      return .moving(bounds: bounds)
    case let .walking(bounds):
      return .walking(bounds: bounds)
    case let .running(bounds):
      return .running(bounds: bounds)
    case let .cycling(bounds):
      return .cycling(bounds: bounds)
    case let .automotive(bounds):
      return .automotive(bounds: bounds)
    }
  }
}

public enum EventAction {
  case start
  case end
}

public struct PlaceEvent {
  public let id: String
  public let location: CLLocationCoordinate2D
  public let date: Date
  public let eventAction: EventAction
  public let label: String?

  init(id: String, location: CLLocationCoordinate2D, date: Date, eventAction: EventAction, label: String? = nil) {
    self.id = id
    self.location = location
    self.date = date
    self.eventAction = eventAction
    self.label = label
  }
}

public enum NextDepth: Int {
  case one = 1, two, three, four, five
}

public enum ContextDuration: TimeInterval {
  case fiveMinutes = 300
  case fifteenMinutes = 900
  case thirtyMinutes = 1800
  case oneHour = 3600
  case fourHours = 14400
  case eightHours = 28800
  case sixteenHours = 57600
  case oneDay = 86400
  case veryLongTime = 604800 // 1 week

  static var all: [ContextDuration] {
    return [.fiveMinutes, .fifteenMinutes, .thirtyMinutes, .oneHour, .fourHours, .eightHours, .sixteenHours, .oneDay, .veryLongTime]
  }

  func description() -> String {
    switch self {
    case .fiveMinutes:
      return "5 minutes"
    case .fifteenMinutes:
      return "15 minutes"
    case .thirtyMinutes:
      return "30 minutes"
    case .oneHour:
      return "one hour"
    case .fourHours:
      return "4 hours"
    case .eightHours:
      return "8 hours"
    case .sixteenHours:
      return "16 hours"
    case .oneDay:
      return "a day"
    case .veryLongTime:
      return "a week"
    }
  }
}

public enum DurationConstraint {
  case min(value: ContextDuration)
  case max(value: ContextDuration)
  case minMax(minValue: ContextDuration, maxValue: ContextDuration)
  case exactly(value: ContextDuration)
  case none

  func description() -> String {
    switch self {
    case let .min(value):
      return "at least \(value.description())"
    case let .max(value):
      return "less than \(value.description())"
    case let .minMax(minValue, maxValue):
      return "between \(minValue.description()) and \(maxValue.description())"
    case let .exactly(value):
      return value.description()
    case .none:
      return "unknown"
    }
  }
}

public enum NotificationTimingDuration: TimeInterval {
  case fiveSeconds = 5
  case fiveMinutes = 300
  case fifteenMinutes = 900
  case oneHour = 3600

//  static var all: [NotificationTimingDuration] {
//    return [.fiveMinutes, .fifteenMinutes, .oneHour]
//  }
}

public enum NotificationTiming {
  case after(delay: NotificationTimingDuration)
  case upon
}

public enum Context {
  case arrivedAt(type: PlaceType)
  case departedFrom(type: PlaceType)
  case onTrip(type: TripType, from: PlaceType, to: PlaceType)
  case onWifi
  case notOnWifi
  case onCell
  case notOnCell
  case reachable
  case notReachable
  case pluggedIn
  case notPluggedIn
  case moving
  case notMoving
  case walking
  case notWalking
  case running
  case notRunning
  case cycling
  case notCycling
  case automotive
  case notAutomotive
}
