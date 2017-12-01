public final class ContextStateCollection: Codable {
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

  init(created: Date = now,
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

extension ContextStateCollection: Equatable {
  public static func ==(lhs: ContextStateCollection, rhs: ContextStateCollection) -> Bool {
    return lhs.created == rhs.created
      && lhs.arrival == rhs.arrival
      && lhs.earlyArrival == rhs.earlyArrival
      && lhs.normalArrival == rhs.normalArrival
      && lhs.lateArrival == rhs.lateArrival
      && lhs.arrivedAtRarely == rhs.arrivedAtRarely
      && lhs.arrivedAtSometimes == rhs.arrivedAtSometimes
      && lhs.arrivedAtOften == rhs.arrivedAtOften
      && lhs.departure == rhs.departure
      && lhs.earlyDeparture == rhs.earlyDeparture
      && lhs.normalDeparture == rhs.normalDeparture
      && lhs.lateDeparture == rhs.lateDeparture
      && lhs.departedFromRarely == rhs.departedFromRarely
      && lhs.departedFromSometimes == rhs.departedFromSometimes
      && lhs.departedFromOften == rhs.departedFromOften
      && lhs.atPlace == rhs.atPlace
      && lhs.atPlaceEarly == rhs.atPlaceEarly
      && lhs.atPlaceNormalTime == rhs.atPlaceNormalTime
      && lhs.atPlaceLate == rhs.atPlaceLate
      && lhs.atPlaceNormalDuration == rhs.atPlaceNormalDuration
      && lhs.atPlaceLonger == rhs.atPlaceLonger
      && lhs.atPlaceRarely == rhs.atPlaceRarely
      && lhs.atPlaceSometimes == rhs.atPlaceSometimes
      && lhs.atPlaceOften == rhs.atPlaceOften
      && lhs.onTrip == rhs.onTrip
      && lhs.homeCycle == rhs.homeCycle
      && lhs.workCycle == rhs.workCycle
      && lhs.onWifi == rhs.onWifi
      && lhs.pluggedIn == rhs.pluggedIn
      && lhs.stationary == rhs.stationary
      && lhs.moving == rhs.moving
      && lhs.walking == rhs.walking
      && lhs.running == rhs.running
      && lhs.cycling == rhs.cycling
      && lhs.automotive == rhs.automotive
      && lhs.weekend == rhs.weekend
      && lhs.morning == rhs.morning
      && lhs.afternoon == rhs.afternoon
      && lhs.evening == rhs.evening
      && lhs.night == rhs.night
      && lhs.foreground == rhs.foreground
      && lhs.background == rhs.background
  }
}
