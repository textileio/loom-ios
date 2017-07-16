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

public enum TripMode {
  case unknown
  case walking
  case running
  case biking
  case automotive
  case driving
  case bus
  case train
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
  case current(start: Date, end: TimePrediction)
  case future(start: TimePrediction, end: TimePrediction)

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

public typealias PlaceData = (place: Place, bounds: Bounds, confidence: Double)
public typealias TripData = (trip: Trip, bounds: Bounds, confidence: Double)

public enum State {

  case unknown
  case place(data: PlaceData)
  case trip(data: TripData)

  public var id: String {
    switch self {
    case .unknown:
      return ""
    case let .place(data):
      return data.place.id
    case let .trip(data):
      return data.trip.id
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
    }
  }

  func update(bounds newBounds: Bounds) -> State {
    switch self {
    case .unknown:
      return State.unknown
    case let .place(data):
      return State.place(data: (place: data.place, bounds: newBounds, confidence: data.confidence))
    case let .trip(data):
      return State.trip(data: (trip: data.trip, bounds: newBounds, confidence: data.confidence))
    }
  }
}

public enum NextDepth: Int {
  case one = 1, two, three, four, five
}

/// Subscription method for user departure to known locations and stopovers
///
/// .home, .any 
public enum PlaceType: Equatable {
  case home
  case work
  case any
  case location(location: CLLocation)

  public static func ==(lhs: PlaceType, rhs: PlaceType) -> Bool {
    switch (lhs, rhs) {
    case (.home, .home):
      return true
    case (.work, .work):
      return true
    case (.any, .any):
      return true
    case (.location(let location1), .location(let location2)):
      return location1.distance(from: location2) <= 100
    default:
      return false
    }
  }
}

public struct StateEvent {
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

// MARK - New Context stuff

public enum NotificationTimingDuration: TimeInterval {
  case fiveMinutes = 300
  case fifteenMinutes = 900
  case oneHour = 3600

  static var all: [NotificationTimingDuration] {
    return [.fiveMinutes, .fifteenMinutes, .oneHour]
  }
}

public enum StateDuration: TimeInterval, Comparable {
  case fiveMinutes = 300
  case fifteenMinutes = 900
  case thirtyMinutes = 1800
  case oneHour = 3600
  case fourHours = 14400
  case eightHours = 28800
  case sixteenHours = 57600
  case oneDay = 86400
  case veryLongTime = 604800 // 1 week

  static var all: [StateDuration] {
    return [.fiveMinutes, .fifteenMinutes, .thirtyMinutes,
            .oneHour, .fourHours, .eightHours, .sixteenHours, .oneDay, .veryLongTime]
  }

  public static func <(lhs: StateDuration, rhs: StateDuration) -> Bool {
    return lhs.rawValue < rhs.rawValue
  }

  public static func <=(lhs: StateDuration, rhs: StateDuration) -> Bool {
    return lhs.rawValue <= rhs.rawValue
  }

  public static func >=(lhs: StateDuration, rhs: StateDuration) -> Bool {
    return lhs.rawValue >= rhs.rawValue
  }

  public static func >(lhs: StateDuration, rhs: StateDuration) -> Bool {
    return lhs.rawValue > rhs.rawValue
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

public enum DurationConstraint: Equatable {
  case min(value: StateDuration)
  case max(value: StateDuration)
  case minMax(minValue: StateDuration, maxValue: StateDuration)
  case exactly(value: StateDuration)
  case none

  public static func ==(lhs: DurationConstraint, rhs: DurationConstraint) -> Bool {
    switch (lhs, rhs) {
    case (.none, _), (_, .none):
      return true
    case (.exactly(let exactly), .min(let min)):
      return exactly >= min
    case (.min(let min), .exactly(let exactly)):
      return exactly >= min
    case (.exactly(let exactly), .max(let max)):
      return exactly <= max
    case (.max(let max), .exactly(let exactly)):
      return exactly <= max
    case (.exactly(let exactly), .minMax(let min, let max)):
      return exactly >= min && exactly <= max
    case (.minMax(let min, let max), .exactly(let exactly)):
      return exactly >= min && exactly <= max
    default:
      return false
    }
  }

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

public enum NotificationTiming: Equatable {
//  case before(leadTime: NotificationTimingDuration)
  case after(delay: NotificationTimingDuration)
  case upon

  public static func ==(lhs: NotificationTiming, rhs: NotificationTiming) -> Bool {
    switch (lhs, rhs) {
//    case (.before(let leadTime1), .before(let leadTime2)):
//      return leadTime1 == leadTime2
    case (.after(let trailTime1), .after(let trailTime2)):
      return trailTime1 == trailTime2
    case (.upon, .upon):
      return true
    default:
      return false
    }
  }
}

public enum EventAction {
  case enter
  case exit
  case during
}

public enum EventState: Equatable {
  case place(type: PlaceType)
  case wifi
  case wwan
  case connectivity
  case noConnectivity
  case pluggedIn
  case notPluggedIn
  case moving
  case notMoving
  case walking
  case running
  case cycling
  case automotive
//  case trip(from: PlaceType, to: PlaceType)

  public static func ==(lhs: EventState, rhs: EventState) -> Bool {
    switch (lhs, rhs) {
    case (.place(let type1), .place(let type2)):
      return type1 == type2
    case (.wifi, .wifi):
      return true
    case (.wwan, .wwan):
      return true
    case (.connectivity, .connectivity):
      return true
    case (.noConnectivity, .noConnectivity):
      return true
    case (.pluggedIn, .pluggedIn):
      return true
    case (.notPluggedIn, .notPluggedIn):
      return true
    case (.moving, .moving):
      return true
    case (.notMoving, .notMoving):
      return true
    case (.walking, .walking):
      return true
    case (.running, .running):
      return true
    case (.cycling, .cycling):
      return true
    case (.automotive, .automotive):
      return true
//    case (let .trip(fromType1, toType1), let .trip(fromType2, toType2)):
//      return fromType1 == fromType2 && toType1 == toType2
    default:
      return false
    }
  }
}

public struct Context: Equatable {
  let id: String
  let notificationTiming: NotificationTiming
  let eventAction: EventAction
  let eventState: EventState
  let durationConstraint: DurationConstraint

  init(id: String, notificationTiming: NotificationTiming, eventAction: EventAction, eventState: EventState, durationConstraint: DurationConstraint = .none) {
    self.id = id
    self.notificationTiming = notificationTiming
    self.eventAction = eventAction
    self.eventState = eventState
    self.durationConstraint = durationConstraint
  }

  // Ignoring id since this is primarily used for matching Context constraints, unrelated to id
  public static func ==(lhs: Context, rhs: Context) -> Bool {
    return lhs.notificationTiming == rhs.notificationTiming
      && lhs.eventAction == rhs.eventAction
      && lhs.eventState == rhs.eventState
      && lhs.durationConstraint == rhs.durationConstraint
  }
}
