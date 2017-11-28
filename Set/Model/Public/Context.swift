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

extension Context: Equatable {
  public static func ==(lhs: Context, rhs: Context) -> Bool {
    switch (lhs, rhs) {
    case (.any, .any):
      return true
    case (.tracked(let lEvent, let lConditions), .tracked(let rEvent, let rConditions)):
      return lEvent == rEvent && lConditions == rConditions
    case (.arrivedAt(let lType, let lConditions), .arrivedAt(let rType, let rConditions)):
      return lType == rType && lConditions == rConditions
    case (.willArriveAt(let lType, let lInFutureInterval), .willArriveAt(let rType, let rInFutureInterval)):
      return lType == rType && lInFutureInterval == rInFutureInterval
    case (.departedFrom(let lType, let lConditions), .departedFrom(let rType, let rConditions)):
      return lType == rType && lConditions == rConditions
    case (.atPlace(let lType, let lConditions), .atPlace(let rType, let rConditions)):
      return lType == rType && lConditions == rConditions
    case (.notAtPlace(let lType), .notAtPlace(let rType)):
      return lType == rType
    case (.onTrip(let lType, let lFrom, let lTo), .onTrip(let rType, let rFrom, let rTo)):
      return lType == rType && lFrom == rFrom && lTo == rTo
    case (.optimized(let lEvent), .optimized(let rEvent)):
      return lEvent == rEvent
    case (.onWifi, .onWifi):
      return true
    case (.notOnWifi, .notOnWifi):
      return true
    case (.pluggedIn, .pluggedIn):
      return true
    case (.notPluggedIn, .notPluggedIn):
      return true
    case (.unplugged, .unplugged):
      return true
    case (.moving, .moving):
      return true
    case (.notMoving, .notMoving):
      return true
    case (.walking, .walking):
      return true
    case (.notWalking, .notWalking):
      return true
    case (.running, .running):
      return true
    case (.notRunning, .notRunning):
      return true
    case (.cycling, .cycling):
      return true
    case (.notCycling, .notCycling):
      return true
    case (.automotive, .automotive):
      return true
    case (.notAutomotive, .notAutomotive):
      return true
    case (.weekend, .weekend):
      return true
    case (.notWeekend, .notWeekend):
      return true
    case (.weekday, .weekday):
      return true
    case (.notWeekday, .notWeekday):
      return true
    case (.morning, .morning):
      return true
    case (.notMorning, .notMorning):
      return true
    case (.afternoon, .afternoon):
      return true
    case (.notAfternoon, .notAfternoon):
      return true
    case (.evening, .evening):
      return true
    case (.notEvening, .notEvening):
      return true
    case (.night, .night):
      return true
    case (.notNight, .notNight):
      return true
    case (.foreground, .foreground):
      return true
    case (.background, .background):
      return true
    default:
      return false
    }
  }
}

extension Context: Codable {

  enum Keys: String, CodingKey {
    case type
    case event
    case conditions
    case placeType
    case tripType
    case inFutureInterval
    case from
    case to
  }

  enum Types: String, Codable {
    case any
    case tracked
    case arrivedAt
    case willArriveAt
    case departedFrom
    case atPlace
    case notAtPlace
    case onTrip
    case optimized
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

  public init(from decoder: Decoder) throws {
    let container = try decoder.container(keyedBy: Keys.self)
    let type = try container.decode(Types.self, forKey: .type)
    switch type {
    case .any:
      self = .any
    case .tracked:
      self = .tracked(
        event: try container.decode(String.self, forKey: .event),
        conditions: try container.decode([Condition].self, forKey: .conditions)
      )
    case .arrivedAt:
      self = .arrivedAt(
        type: try container.decode(PlaceType.self, forKey: .placeType),
        conditions: try container.decode([Condition].self, forKey: .conditions)
      )
    case .willArriveAt:
      self = .willArriveAt(
        type: try container.decode(PlaceType.self, forKey: .placeType),
        inFutureInterval: try container.decode(Double.self, forKey: .inFutureInterval)
      )
    case .departedFrom:
      self = .departedFrom(
        type: try container.decode(PlaceType.self, forKey: .placeType),
        conditions: try container.decode([Condition].self, forKey: .conditions)
      )
    case .atPlace:
      self = .atPlace(
        type: try container.decode(PlaceType.self, forKey: .placeType),
        conditions: try container.decode([Condition].self, forKey: .conditions)
      )
    case .notAtPlace:
      self = .notAtPlace(
        type: try container.decode(PlaceType.self, forKey: .placeType)
      )
    case .onTrip:
      self = .onTrip(
        type: try container.decode(TripType.self, forKey: .tripType),
        from: try container.decode(PlaceType.self, forKey: .from),
        to: try container.decode(PlaceType.self, forKey: .to)
      )
    case .optimized:
      self = .optimized(
        event: try container.decode(String.self, forKey: .event)
      )
    case .onWifi:
      self = .onWifi
    case .notOnWifi:
      self = .notOnWifi
    case .pluggedIn:
      self = .pluggedIn
    case .notPluggedIn:
      self = .notPluggedIn
    case .unplugged:
      self = .unplugged
    case .moving:
      self = .moving
    case .notMoving:
      self = .notMoving
    case .walking:
      self = .walking
    case .notWalking:
      self = .notWalking
    case .running:
      self = .running
    case .notRunning:
      self = .notRunning
    case .cycling:
      self = .cycling
    case .notCycling:
      self = .notCycling
    case .automotive:
      self = .automotive
    case .notAutomotive:
      self = .notAutomotive
    case .weekend:
      self = .weekend
    case .notWeekend:
      self = .notWeekend
    case .weekday:
      self = .weekday
    case .notWeekday:
      self = .notWeekday
    case .morning:
      self = .morning
    case .notMorning:
      self = .notMorning
    case .afternoon:
      self = .afternoon
    case .notAfternoon:
      self = .notAfternoon
    case .evening:
      self = .evening
    case .notEvening:
      self = .notEvening
    case .night:
      self = .night
    case .notNight:
      self = .notNight
    case .foreground:
      self = .foreground
    case .background:
      self = .background
    }
  }

  public func encode(to encoder: Encoder) throws {
    var container = encoder.container(keyedBy: Keys.self)
    switch self {
    case .any:
      try container.encode(Types.any, forKey: .type)
    case .tracked(let event, let conditions):
      try container.encode(Types.tracked, forKey: .type)
      try container.encode(event, forKey: .event)
      try container.encode(conditions, forKey: .conditions)
    case .arrivedAt(let type, let conditions):
      try container.encode(Types.arrivedAt, forKey: .type)
      try container.encode(type, forKey: .placeType)
      try container.encode(conditions, forKey: .conditions)
    case .willArriveAt(let type, let inFutureInterval):
      try container.encode(Types.willArriveAt, forKey: .type)
      try container.encode(type, forKey: .placeType)
      try container.encode(inFutureInterval, forKey: .inFutureInterval)
    case .departedFrom(let type, let conditions):
      try container.encode(Types.departedFrom, forKey: .type)
      try container.encode(type, forKey: .placeType)
      try container.encode(conditions, forKey: .conditions)
    case .atPlace(let type, let conditions):
      try container.encode(Types.atPlace, forKey: .type)
      try container.encode(type, forKey: .placeType)
      try container.encode(conditions, forKey: .conditions)
    case .notAtPlace(let type):
      try container.encode(Types.notAtPlace, forKey: .type)
      try container.encode(type, forKey: .placeType)
    case .onTrip(let type, let from, let to):
      try container.encode(Types.onTrip, forKey: .type)
      try container.encode(type, forKey: .tripType)
      try container.encode(from, forKey: .from)
      try container.encode(to, forKey: .to)
    case .optimized(let event):
      try container.encode(Types.optimized, forKey: .type)
      try container.encode(event, forKey: .event)
    case .onWifi:
      try container.encode(Types.onWifi, forKey: .type)
    case .notOnWifi:
      try container.encode(Types.notOnWifi, forKey: .type)
    case .pluggedIn:
      try container.encode(Types.pluggedIn, forKey: .type)
    case .notPluggedIn:
      try container.encode(Types.notPluggedIn, forKey: .type)
    case .unplugged:
      try container.encode(Types.unplugged, forKey: .type)
    case .moving:
      try container.encode(Types.moving, forKey: .type)
    case .notMoving:
      try container.encode(Types.notMoving, forKey: .type)
    case .walking:
      try container.encode(Types.walking, forKey: .type)
    case .notWalking:
      try container.encode(Types.notWalking, forKey: .type)
    case .running:
      try container.encode(Types.running, forKey: .type)
    case .notRunning:
      try container.encode(Types.notRunning, forKey: .type)
    case .cycling:
      try container.encode(Types.cycling, forKey: .type)
    case .notCycling:
      try container.encode(Types.notCycling, forKey: .type)
    case .automotive:
      try container.encode(Types.automotive, forKey: .type)
    case .notAutomotive:
      try container.encode(Types.notAutomotive, forKey: .type)
    case .weekend:
      try container.encode(Types.weekend, forKey: .type)
    case .notWeekend:
      try container.encode(Types.notWeekend, forKey: .type)
    case .weekday:
      try container.encode(Types.weekday, forKey: .type)
    case .notWeekday:
      try container.encode(Types.notWeekday, forKey: .type)
    case .morning:
      try container.encode(Types.morning, forKey: .type)
    case .notMorning:
      try container.encode(Types.notMorning, forKey: .type)
    case .afternoon:
      try container.encode(Types.afternoon, forKey: .type)
    case .notAfternoon:
      try container.encode(Types.notAfternoon, forKey: .type)
    case .evening:
      try container.encode(Types.evening, forKey: .type)
    case .notEvening:
      try container.encode(Types.notEvening, forKey: .type)
    case .night:
      try container.encode(Types.night, forKey: .type)
    case .notNight:
      try container.encode(Types.notNight, forKey: .type)
    case .foreground:
      try container.encode(Types.foreground, forKey: .type)
    case .background:
      try container.encode(Types.background, forKey: .type)
    }
  }
}
