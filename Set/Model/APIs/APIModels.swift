import Foundation
import CoreLocation

public struct Place {
  public let id: String
  public let location: CLLocationCoordinate2D?
  public let labels: [String]

  init(id: String, location: CLLocationCoordinate2D?, labels: [String] = []) {
    self.id = id
    self.location = location
    self.labels = labels
  }
}

public enum PlaceType {
  case home
  case work
  case any
  case labeled(_: String)
  case location(_: CLLocation)
}

public struct Trip {
  public let id: String
  public let start: Place
  public let end: Place?
  public let distance: Double
  public let mode: TripMode
  public let labels: [String]

  init(id: String, start: Place, end: Place? = nil, distance: Double, mode: TripMode, labels: [String] = []) {
    self.id = id
    self.start = start
    self.end = end
    self.distance = distance
    self.mode = mode
    self.labels = labels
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
        return now.timeIntervalSince(start)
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

  public func description() -> String {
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

public struct EventPrediction {
  public var events: [String]
  public var confidence: Double

  public func description() -> String {
    return events.joined(separator: " and ")
  }
}

public enum DurationPredictionBounds {
  case min(value: DurationPrediction, confidence: Double)
  case max(value: DurationPrediction, confidence: Double)
  case minMax(minValue: DurationPrediction, maxValue: DurationPrediction, confidence: Double)
  case exactly(value: DurationPrediction, confidence: Double)
  case none

  public func description() -> String {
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

  public func confidence() -> Double {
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

  static func toDict(_ state: ContextState?) -> [String : Any] {
    var dict: [String : Any] = [:]
    guard let state = state else { return dict }
    dict["\(state.name)"] = true
    dict["\(state.name)Duration"] = state.bounds.duration ?? 0
    return dict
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

  static func toDict(_ state: PlaceContextState?) -> [String : Any] {
    var dict: [String : Any] = [:]
    guard let state = state else { return dict }
    dict["\(state.name)"] = true
    dict["\(state.name)Duration"] = state.bounds.duration ?? 0
    dict["\(state.name)Confidence"] = state.confidence
    dict["\(state.name)Labels"] = state.place.labels.joined(separator: ",")
    if let location = state.place.location {
      dict["\(state.name)Location"] = "\(location.latitude),\(location.longitude)"
    }
    return dict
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

  static func toDict(_ state: TripContextState?) -> [String : Any] {
    var dict: [String : Any] = [:]
    guard let state = state else { return dict }
    dict["\(state.name)"] = true
    dict["\(state.name)Duration"] = state.bounds.duration ?? 0
    dict["\(state.name)Confidence"] = state.confidence
    dict["\(state.name)Distance"] = state.trip.distance
    dict["\(state.name)Mode"] = state.trip.mode
    dict["\(state.name)Labels"] = state.trip.labels.joined(separator: ",")
    dict["\(state.name)FromLabels"] = state.trip.start.labels.joined(separator: ",")
    if let location = state.trip.start.location {
      dict["\(state.name)FromLocation"] = "\(location.latitude),\(location.longitude)"
    }
    if let end = state.trip.end {
      dict["\(state.name)ToLabels"] = end.labels.joined(separator: ",")
      if let location = end.location {
        dict["\(state.name)ToLocation"] = "\(location.latitude),\(location.longitude)"
      }
    }
    return dict
  }
}

public struct CycleContextState: State {
  public let name: String
  public let bounds: Bounds
  public let confidence: Double
  public let places: [Place]
  public let offsets: [Double]
  public let from: Date

  init(name: String = "", bounds: Bounds, confidence: Double, places: [Place], offsets: [Double], from: Date) {
    self.name = name
    self.bounds = bounds
    self.confidence = confidence
    self.places = places
    self.offsets = offsets
    self.from = from
  }

  static func toDict(_ state: CycleContextState?) -> [String : Any] {
    var dict: [String : Any] = [:]
    guard let state = state else { return dict }
    dict["\(state.name)"] = true
    dict["\(state.name)Duration"] = state.bounds.duration ?? 0
    dict["\(state.name)Confidence"] = state.confidence
    dict["\(state.name)From"] = state.from.timeIntervalSince1970
    for (i, place) in state.places.enumerated() {
      guard let location = place.location else {
        continue
      }
      dict["\(state.name)Location\(i)"] = "\(location.latitude),\(location.longitude)"
      dict["\(state.name)LocationOffset\(i)"] = state.offsets[safe: i] ?? -1
    }
    return dict
  }
}

public final class ContextStateCollection {
  let id: String
  public let created: Date
  public let arrival: PlaceContextState?
  public let earlyArrival: PlaceContextState?
  public let normalArrival: PlaceContextState?
  public let lateArrival: PlaceContextState?
  public let arrivedAtRarely: PlaceContextState?
  public let arrivedAtSometimes: PlaceContextState?
  public let arrivedAtOften: PlaceContextState?
  public let departure: PlaceContextState?
  public let earlyDeparture: PlaceContextState?
  public let normalDeparture: PlaceContextState?
  public let lateDeparture: PlaceContextState?
  public let departedFromRarely: PlaceContextState?
  public let departedFromSometimes: PlaceContextState?
  public let departedFromOften: PlaceContextState?
  public let atPlace: PlaceContextState?
  public let atPlaceEarly: PlaceContextState?
  public let atPlaceNormalTime: PlaceContextState?
  public let atPlaceLate: PlaceContextState?
  public let atPlaceNormalDuration: PlaceContextState?
  public let atPlaceLonger: PlaceContextState?
  public let atPlaceRarely: PlaceContextState?
  public let atPlaceSometimes: PlaceContextState?
  public let atPlaceOften: PlaceContextState?
  public let onTrip: TripContextState?
  public let homeCycle: CycleContextState?
  public let workCycle: CycleContextState?
  public let onWifi: ContextState?
  public let pluggedIn: ContextState?
  public let stationary: ContextState?
  public let moving: ContextState?
  public let walking: ContextState?
  public let running: ContextState?
  public let cycling: ContextState?
  public let automotive: ContextState?
  public let weekend: ContextState?
  public let morning: ContextState?
  public let afternoon: ContextState?
  public let evening: ContextState?
  public let night: ContextState?
  public let foreground: ContextState?
  public let background: ContextState?

  init(id: String,
       created: Date = now,
       arrival: PlaceContextState? = nil,
       earlyArrival: PlaceContextState? = nil,
       normalArrival: PlaceContextState? = nil,
       lateArrival: PlaceContextState? = nil,
       arrivedAtRarely: PlaceContextState? = nil,
       arrivedAtSometimes: PlaceContextState? = nil,
       arrivedAtOften: PlaceContextState? = nil,
       departure: PlaceContextState? = nil,
       earlyDeparture: PlaceContextState? = nil,
       normalDeparture: PlaceContextState? = nil,
       lateDeparture: PlaceContextState? = nil,
       departedFromRarely: PlaceContextState? = nil,
       departedFromSometimes: PlaceContextState? = nil,
       departedFromOften: PlaceContextState? = nil,
       atPlace: PlaceContextState? = nil,
       atPlaceEarly: PlaceContextState? = nil,
       atPlaceNormalTime: PlaceContextState? = nil,
       atPlaceLate: PlaceContextState? = nil,
       atPlaceNormalDuration: PlaceContextState? = nil,
       atPlaceLonger: PlaceContextState? = nil,
       atPlaceRarely: PlaceContextState? = nil,
       atPlaceSometimes: PlaceContextState? = nil,
       atPlaceOften: PlaceContextState? = nil,
       onTrip: TripContextState? = nil,
       homeCycle: CycleContextState? = nil,
       workCycle: CycleContextState? = nil,
       onWifi: ContextState? = nil,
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
    self.arrivedAtRarely = arrivedAtRarely
    self.arrivedAtSometimes = arrivedAtSometimes
    self.arrivedAtOften = arrivedAtOften
    self.departure = departure
    self.earlyDeparture = earlyDeparture
    self.normalDeparture = normalDeparture
    self.lateDeparture = lateDeparture
    self.departedFromRarely = departedFromRarely
    self.departedFromSometimes = departedFromSometimes
    self.departedFromOften = departedFromOften
    self.atPlace = atPlace
    self.atPlaceEarly = atPlaceEarly
    self.atPlaceNormalTime = atPlaceNormalTime
    self.atPlaceLate = atPlaceLate
    self.atPlaceNormalDuration = atPlaceNormalDuration
    self.atPlaceLonger = atPlaceLonger
    self.atPlaceRarely = atPlaceRarely
    self.atPlaceSometimes = atPlaceSometimes
    self.atPlaceOften = atPlaceOften
    self.onTrip = onTrip
    self.homeCycle = homeCycle
    self.workCycle = workCycle
    self.onWifi = onWifi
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
    var dict: [String : Any] = ["created": created.iso8601]
    dict += PlaceContextState.toDict(arrival)
    dict += PlaceContextState.toDict(earlyArrival)
    dict += PlaceContextState.toDict(normalArrival)
    dict += PlaceContextState.toDict(lateArrival)
    dict += PlaceContextState.toDict(arrivedAtRarely)
    dict += PlaceContextState.toDict(arrivedAtSometimes)
    dict += PlaceContextState.toDict(arrivedAtOften)
    dict += PlaceContextState.toDict(departure)
    dict += PlaceContextState.toDict(earlyDeparture)
    dict += PlaceContextState.toDict(normalDeparture)
    dict += PlaceContextState.toDict(lateDeparture)
    dict += PlaceContextState.toDict(departedFromRarely)
    dict += PlaceContextState.toDict(departedFromSometimes)
    dict += PlaceContextState.toDict(departedFromOften)
    dict += PlaceContextState.toDict(atPlace)
    dict += PlaceContextState.toDict(atPlaceEarly)
    dict += PlaceContextState.toDict(atPlaceNormalTime)
    dict += PlaceContextState.toDict(atPlaceLate)
    dict += PlaceContextState.toDict(atPlaceNormalDuration)
    dict += PlaceContextState.toDict(atPlaceLonger)
    dict += PlaceContextState.toDict(atPlaceRarely)
    dict += PlaceContextState.toDict(atPlaceSometimes)
    dict += PlaceContextState.toDict(atPlaceOften)
    dict += TripContextState.toDict(onTrip)
    dict += CycleContextState.toDict(homeCycle)
    dict += CycleContextState.toDict(workCycle)
    dict += ContextState.toDict(onWifi)
    dict += ContextState.toDict(pluggedIn)
    dict += ContextState.toDict(stationary)
    dict += ContextState.toDict(moving)
    dict += ContextState.toDict(walking)
    dict += ContextState.toDict(running)
    dict += ContextState.toDict(cycling)
    dict += ContextState.toDict(automotive)
    dict += ContextState.toDict(weekend)
    dict += ContextState.toDict(morning)
    dict += ContextState.toDict(afternoon)
    dict += ContextState.toDict(evening)
    dict += ContextState.toDict(night)
    dict += ContextState.toDict(foreground)
    dict += ContextState.toDict(background)
    return dict
  }
}

public enum StateDepth: Int {
  case one = 1, two, three, four, five
}

public enum EventType {
  case start(bounds: Bounds)
  case end(bounds: Bounds)
  case data(bounds: Bounds)

  public var bounds: Bounds {
    switch self {
    case .start(let bounds):
      return bounds
    case .end(let bounds):
      return bounds
    case .data(let bounds):
      return bounds
    }
  }

  var description: String {
    switch self {
    case .start:
      return "start"
    case .end:
      return "end"
    case .data:
      return "data"
    }
  }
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

public enum Condition {
  case any
  case anyTime
  case normalTime
  case earlierThanNormal
  case laterThanNormal
  case anyDuration
  case normalDuration
  case longerThanNormal
  case anyFrequency
  case lowFrequency
  case mediumFrequency
  case highFrequency
  case lessThan(count: Int, inPastInterval: TimeInterval)
  case lessThanOrEqualTo(count: Int, inPastInterval: TimeInterval)
  case equalTo(count: Int, inPastInterval: TimeInterval)
  case greaterThanOrEqualTo(count: Int, inPastInterval: TimeInterval)
  case greaterThan(count: Int, inPastInterval: TimeInterval)
}

public enum Context {
  case any
  case tracked(event: String, conditions: [Condition])
  case arrivedAt(type: PlaceType, conditions: [Condition])
  case willArriveAt(type: PlaceType, inFutureInterval: Double)
  case departedFrom(type: PlaceType, conditions: [Condition])
  case atPlace(type: PlaceType, conditions: [Condition])
  case notAtPlace(type: PlaceType)
  case onTrip(type: TripType, from: PlaceType, to: PlaceType)
  case optimized(event: String)
  case onWifi
  case notOnWifi
  case pluggedIn
  case notPluggedIn
  case unplugged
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
  case weekday
  case notWeekday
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
  internal let id: String
  public let type: EventType
  public let handlerId: String
  public let created: Date
  internal let info: [String : [String : Any]]
  internal let sdkVersion: String

  init(id: String = UUID().uuidString,
       type: EventType,
       handlerId: String,
       created: Date,
       info: [String : [String : Any]],
       sdkVersion: String = SetSDK.instance.version) {
    self.id = id
    self.type = type
    self.handlerId = handlerId
    self.created = created
    self.info = info
    self.sdkVersion = sdkVersion
  }
}

public struct EventStats {
  public let label: String?
  public let first: Date?
  public let last: Date?
  public let total: Int

  init(label: String, total: Int = 0, first: Date? = nil, last: Date? = nil) {
    self.label = label
    self.first = first
    self.last = last
    self.total = total
  }
}
