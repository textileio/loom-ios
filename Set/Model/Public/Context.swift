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
