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
  public let end: Place?
  public let distance: Double
  public let mode: TripMode
  public let label: String?

  init(id: String, start: Place, end: Place? = nil, distance: Double, mode: TripMode, label: String? = nil) {
    self.id = id
    self.start = start
    self.end = end
    self.distance = distance
    self.mode = mode
    self.label = label
  }
}

public enum TripType: String {
  case any
  case walking
  case running
  case cycling
  case automotive
}

public enum TripMode: String {
  case unknown
  case walking
  case running
  case cycling
  case automotive

  static func from(string: String) -> TripMode {
    switch string {
    case "walking": return .walking
    case "running": return .running
    case "cycling": return .cycling
    case "automotive": return .automotive
    default: return .unknown
    }
  }
}

public struct DatePrediction {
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
  case current(start: Date, end: DatePrediction?)
  case future(start: DatePrediction?, end: DatePrediction?)

  public var duration: TimeInterval? {
    switch self {
    case .unknown:
      return nil
    case let .past(start, end):
      return end.timeIntervalSince(start)
    case let .current(start, end):
      guard let end = end else {
        return Date().timeIntervalSince(start)
      }
      return end.date.timeIntervalSince(start)
    case let .future(start, end):
      guard let start = start, let end = end else { return nil }
      return end.date.timeIntervalSince(start.date)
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

public enum DurationPrediction: TimeInterval {
  case verySoon = 60
  case fiveMinutes = 300
  case fifteenMinutes = 900
  case thirtyMinutes = 1800
  case oneHour = 3600
  case fourHours = 14400
  case eightHours = 28800
  case sixteenHours = 57600
  case oneDay = 86400
  case veryLongTime = 604800 // 1 week

  func description() -> String {
    switch self {
    case .verySoon:
      return "1 minute"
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

public enum DurationPredictionBounds {
  case min(value: DurationPrediction, confidence: Double)
  case max(value: DurationPrediction, confidence: Double)
  case minMax(minValue: DurationPrediction, maxValue: DurationPrediction, confidence: Double)
  case exactly(value: DurationPrediction, confidence: Double)
  case none

  func description() -> String {
    switch self {
    case let .min(value, _):
      return "at least \(value.description())"
    case let .max(value, _):
      return "less than \(value.description())"
    case let .minMax(minValue, maxValue, _):
      return "between \(minValue.description()) and \(maxValue.description())"
    case let .exactly(value, _):
      return value.description()
    case .none:
      return "unknown"
    }
  }

  func confidence() -> Double {
    switch self {
    case let .min(_, confidence):
      return confidence
    case let .max(_, confidence):
      return confidence
    case let .minMax(_, _, confidence):
      return confidence
    case let .exactly(_, confidence):
      return confidence
    case .none:
      return 0
    }
  }
}

public protocol State {
  var name: String { get }
  var bounds: Bounds { get }
  var confidence: Double { get }
}

public struct ContextState: State {
  public let name: String
  public let bounds: Bounds
  public let confidence: Double

  init(name: String = "", bounds: Bounds, confidence: Double) {
    self.name = name
    self.bounds = bounds
    self.confidence = confidence
  }
}

public struct PlaceContextState: State {
  public let name: String
  public let bounds: Bounds
  public let confidence: Double
  public let place: Place

  init(name: String = "", bounds: Bounds, confidence: Double, place: Place) {
    self.name = name
    self.bounds = bounds
    self.confidence = confidence
    self.place = place
  }
}

public struct TripContextState: State {
  public let name: String
  public let bounds: Bounds
  public let confidence: Double
  public let trip: Trip

  init(name: String = "", bounds: Bounds, confidence: Double, trip: Trip) {
    self.name = name
    self.bounds = bounds
    self.confidence = confidence
    self.trip = trip
  }
}

public final class ContextStateCollection {
  let id: String
  let created: Date
  let arrival: PlaceContextState?
  let earlyArrival: PlaceContextState?
  let normalArrival: PlaceContextState?
  let lateArrival: PlaceContextState?
  let departure: PlaceContextState?
  let earlyDeparture: PlaceContextState?
  let normalDeparture: PlaceContextState?
  let lateDeparture: PlaceContextState?
  let atPlace: PlaceContextState?
  let atPlaceEarly: PlaceContextState?
  let atPlaceNormalTime: PlaceContextState?
  let atPlaceLate: PlaceContextState?
  let atPlaceNormalDuration: PlaceContextState?
  let atPlaceLonger: PlaceContextState?
  let trip: TripContextState?
  let wifi: ContextState?
  let cell: ContextState?
  let reachable: ContextState?
  let pluggedIn: ContextState?
  let stationary: ContextState?
  let moving: ContextState?
  let walking: ContextState?
  let running: ContextState?
  let cycling: ContextState?
  let automotive: ContextState?
  let weekend: ContextState?
  let morning: ContextState?
  let afternoon: ContextState?
  let evening: ContextState?
  let night: ContextState?
  let foreground: ContextState?
  let background: ContextState?

  init(id: String,
       created: Date = Date(),
       arrival: PlaceContextState? = nil,
       earlyArrival: PlaceContextState? = nil,
       normalArrival: PlaceContextState? = nil,
       lateArrival: PlaceContextState? = nil,
       departure: PlaceContextState? = nil,
       earlyDeparture: PlaceContextState? = nil,
       normalDeparture: PlaceContextState? = nil,
       lateDeparture: PlaceContextState? = nil,
       atPlace: PlaceContextState? = nil,
       atPlaceEarly: PlaceContextState? = nil,
       atPlaceNormalTime: PlaceContextState? = nil,
       atPlaceLate: PlaceContextState? = nil,
       atPlaceNormalDuration: PlaceContextState? = nil,
       atPlaceLonger: PlaceContextState? = nil,
       trip: TripContextState? = nil,
       wifi: ContextState? = nil,
       cell: ContextState? = nil,
       reachable: ContextState? = nil,
       pluggedIn: ContextState? = nil,
       stationary: ContextState? = nil,
       moving: ContextState? = nil,
       walking: ContextState? = nil,
       running: ContextState? = nil,
       cycling: ContextState? = nil,
       automotive: ContextState? = nil,
       weekend: ContextState? = nil,
       morning: ContextState? = nil,
       afternoon: ContextState? = nil,
       evening: ContextState? = nil,
       night: ContextState? = nil,
       foreground: ContextState? = nil,
       background: ContextState? = nil) {
    self.id = id
    self.created = created
    self.arrival = arrival
    self.earlyArrival = earlyArrival
    self.normalArrival = normalArrival
    self.lateArrival = lateArrival
    self.departure = departure
    self.earlyDeparture = earlyDeparture
    self.normalDeparture = normalDeparture
    self.lateDeparture = lateDeparture
    self.atPlace = atPlace
    self.atPlaceEarly = atPlaceEarly
    self.atPlaceNormalTime = atPlaceNormalTime
    self.atPlaceLate = atPlaceLate
    self.atPlaceNormalDuration = atPlaceNormalDuration
    self.atPlaceLonger = atPlaceLonger
    self.trip = trip
    self.wifi = wifi
    self.cell = cell
    self.reachable = reachable
    self.pluggedIn = pluggedIn
    self.stationary = stationary
    self.moving = moving
    self.walking = walking
    self.running = running
    self.cycling = cycling
    self.automotive = automotive
    self.weekend = weekend
    self.morning = morning
    self.afternoon = afternoon
    self.evening = evening
    self.night = night
    self.foreground = foreground
    self.background = background
  }

  func toDictionary() -> [String : Any] {
    var dict: [String : Any] = [
      "created": created.iso8601
    ]
    if let arrival = arrival {
      dict["atPlace"] = true
      dict["placeDuration"] = arrival.bounds.duration ?? 0
      dict["placeLocation"] = "\(arrival.place.location.latitude),\(arrival.place.location.longitude)"
      dict["placeLabel"] = arrival.place.label ?? "unknown"
    }
    if let departure = departure {
      dict["onTrip"] = true
      dict["tripDuration"] = departure.bounds.duration ?? 0
      dict["tripFromPlaceLocation"] = "\(departure.place.location.latitude),\(departure.place.location.longitude)"
      dict["tripFromPlaceLabel"] = departure.place.label ?? "unknown"
    }
    dict["onWifi"] = wifi != nil
    if let wifi = wifi {
      dict["wifiDuration"] = wifi.bounds.duration ?? 0
    }
    dict["onCell"] = cell != nil
    if let cell = cell {
      dict["cellDuration"] = cell.bounds.duration ?? 0
    }
    dict["reachable"] = reachable != nil
    if let reachable = reachable {
      dict["reachableDuration"] = reachable.bounds.duration ?? 0
    }
    dict["pluggedIn"] = pluggedIn != nil
    if let pluggedIn = pluggedIn {
      dict["pluggedInDuration"] = pluggedIn.bounds.duration ?? 0
    }
    dict["stationary"] = stationary != nil
    if let stationary = stationary {
      dict["stationaryDuration"] = stationary.bounds.duration ?? 0
    }
    dict["moving"] = moving != nil
    if let moving = moving {
      dict["movingDuration"] = moving.bounds.duration ?? 0
    }
    dict["walking"] = walking != nil
    if let walking = walking {
      dict["walkingDuration"] = walking.bounds.duration ?? 0
    }
    dict["running"] = running != nil
    if let running = running {
      dict["runningDuration"] = running.bounds.duration ?? 0
    }
    dict["cycling"] = cycling != nil
    if let cycling = cycling {
      dict["cyclingDuration"] = cycling.bounds.duration ?? 0
    }
    dict["automotive"] = automotive != nil
    if let automotive = automotive {
      dict["automotiveDuration"] = automotive.bounds.duration ?? 0
    }
    dict["weekend"] = weekend != nil
    if let weekend = weekend {
      dict["weekendDuration"] = weekend.bounds.duration ?? 0
    }
    dict["morning"] = morning != nil
    if let morning = morning {
      dict["morningDuration"] = morning.bounds.duration ?? 0
    }
    dict["afternoon"] = afternoon != nil
    if let afternoon = afternoon {
      dict["afternoonDuration"] = afternoon.bounds.duration ?? 0
    }
    dict["evening"] = evening != nil
    if let evening = evening {
      dict["eveningDuration"] = evening.bounds.duration ?? 0
    }
    dict["night"] = night != nil
    if let night = night {
      dict["nightDuration"] = night.bounds.duration ?? 0
    }
    dict["foreground"] = foreground != nil
    if let foreground = foreground {
      dict["foregroundDuration"] = foreground.bounds.duration ?? 0
    }
    dict["background"] = background != nil
    if let background = background {
      dict["backgroundDuration"] = background.bounds.duration ?? 0
    }
    return dict
  }
}

public enum StateDepth: Int {
  case one = 1, two, three, four, five
}

public enum EventType {
  case start(state: ContextStateCollection)
  case end(state: ContextStateCollection)
  case data(bounds: Bounds, state: ContextStateCollection)
}

public enum EventDelay: TimeInterval {
  case fiveSeconds = 5
  case fifteenSeconds = 15
  case thirtySeconds = 30
  case oneMinute = 60
  case fiveMinutes = 300
  case fifteenMinutes = 900
  case thirtyMinutes = 1800
  case oneHour = 3600

  static func nearestCeil(toDelay delay: TimeInterval) -> EventDelay {
    if delay <= 5 {
      return .fiveSeconds
    }
    if delay <= 15 {
      return .fifteenSeconds
    }
    if delay <= 30 {
      return .thirtySeconds
    }
    if delay <= 60 {
      return .oneMinute
    }
    if delay <= 300 {
      return .fiveMinutes
    }
    if delay <= 900 {
      return .fifteenMinutes
    }
    if delay <= 1800 {
      return .thirtyMinutes
    }
    return .oneHour
  }
}

public enum EventTiming {
  case after(delay: EventDelay)
  case upon
}

public enum TimeNormality: String {
  case any
  case normal
  case earlierThanNormal
  case laterThanNormal
}

public enum DurationNormality: String {
  case any
  case normal
  case longerThanNormal
}

public enum Context {
  case any
  case arrivedAt(type: PlaceType, normality: TimeNormality)
  case departedFrom(type: PlaceType, normality: TimeNormality)
  case atPlace(type: PlaceType, timeNormality: TimeNormality, durationNormality: DurationNormality)
//  case beforeDepartFrom(type: PlaceType)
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
  case weekend
  case notWeekend
  case morning
  case notMorning
  case afternoon
  case notAfternoon
  case evening
  case notEvening
  case night
  case notNight
  case foreground
  case background
}

public struct ContextEvent {
  let type: EventType
  let created: Date
}
