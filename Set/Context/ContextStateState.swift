import UIKit

internal final class ContextMatch {
  var result: Bool
  var info: [String : [String : Any]]

  init(result: Bool = false, info: [String : [String : Any]] = [:]) {
    self.result = result
    self.info = info
  }
}

internal final class ContextStateState: Updatable {

  private let instance: SetSDK

  private let arrival: ArrivalContext
  private let earlyArrival: EarlyArrivalContext
  private let normalArrival: NormalArrivalContext
  private let lateArrival: LateArrivalContext
  private let arrivedAtRarely: ArrivedAtRarelyContext
  private let arrivedAtSometimes: ArrivedAtSometimesContext
  private let arrivedAtOften: ArrivedAtOftenContext

  private let homeCycle: CycleContext
  private let workCycle: CycleContext

  private let departure: DepartureContext
  private let earlyDeparture: EarlyDepartureContext
  private let normalDeparture: NormalDepartureContext
  private let lateDeparture: LateDepartureContext
  private let departedFromRarely: DepartedFromRarelyContext
  private let departedFromSometimes: DepartedFromSometimesContext
  private let departedFromOften: DepartedFromOftenContext

  private let atPlace: AtPlaceContext
  private let atPlaceEarly: AtPlaceEarlyContext
  private let atPlaceNormalTime: AtPlaceNormalTimeContext
  private let atPlaceLate: AtPlaceLateContext
  private let atPlaceNormalDuration: AtPlaceNormalDurationContext
  private let atPlaceLonger: AtPlaceLongerContext
  private let atPlaceRarely: AtPlaceRarelyContext
  private let atPlaceSometimes: AtPlaceSometimesContext
  private let atPlaceOften: AtPlaceOftenContext

  private let onTrip: OnTripContext

  private let stationary: StationaryContext
  private let moving: MovingContext
  private let walking: WalkingContext
  private let running: RunningContext
  private let cycling: CyclingContext
  private let automotive: AutomotiveContext

  private let weekend: WeekendContext
  private let morning: MorningContext
  private let afternoon: AfternoonContext
  private let evening: EveningContext
  private let night: NightContext

  private let foreground: ForegroundContext
  private let background: BackgroundContext
  private let onWifi: OnWifiContext
  private let pluggedIn: PluggedInContext

  private(set) var collection: ContextStateCollection?

  init(instance: SetSDK) {
    self.instance = instance

    arrival = ArrivalContext()
    earlyArrival = EarlyArrivalContext()
    normalArrival = NormalArrivalContext()
    lateArrival = LateArrivalContext()
    arrivedAtRarely = ArrivedAtRarelyContext()
    arrivedAtSometimes = ArrivedAtSometimesContext()
    arrivedAtOften = ArrivedAtOftenContext()

    homeCycle = CycleContext(name: "homeCycleContext")
    workCycle = CycleContext(name: "workCycleContext")

    departure = DepartureContext()
    earlyDeparture = EarlyDepartureContext()
    normalDeparture = NormalDepartureContext()
    lateDeparture = LateDepartureContext()
    departedFromRarely = DepartedFromRarelyContext()
    departedFromSometimes = DepartedFromSometimesContext()
    departedFromOften = DepartedFromOftenContext()

    atPlace = AtPlaceContext()
    atPlaceEarly = AtPlaceEarlyContext()
    atPlaceNormalTime = AtPlaceNormalTimeContext()
    atPlaceLate = AtPlaceLateContext()

    atPlaceNormalDuration = AtPlaceNormalDurationContext()
    atPlaceLonger = AtPlaceLongerContext()

    atPlaceRarely = AtPlaceRarelyContext()
    atPlaceSometimes = AtPlaceSometimesContext()
    atPlaceOften = AtPlaceOftenContext()

    onTrip = OnTripContext()

    stationary = StationaryContext()
    moving = MovingContext()
    walking = WalkingContext()
    running = RunningContext()
    cycling = CyclingContext()
    automotive = AutomotiveContext()

    weekend = WeekendContext()

    morning = MorningContext()
    afternoon = AfternoonContext()
    evening = EveningContext()
    night = NightContext()

    foreground = ForegroundContext()
    background = BackgroundContext()

    pluggedIn = PluggedInContext()

    onWifi = OnWifiContext()
  }

  func set(collection: ContextStateCollection) {
    self.collection = collection

    arrival.set(state: collection.arrival)
    earlyArrival.set(state: collection.earlyArrival)
    normalArrival.set(state: collection.normalArrival)
    lateArrival.set(state: collection.lateArrival)
    arrivedAtRarely.set(state: collection.arrivedAtRarely)
    arrivedAtSometimes.set(state: collection.arrivedAtSometimes)
    arrivedAtOften.set(state: collection.arrivedAtOften)

    homeCycle.set(state: collection.homeCycle)
    workCycle.set(state: collection.workCycle)

    departure.set(state: collection.departure)
    earlyDeparture.set(state: collection.earlyDeparture)
    normalDeparture.set(state: collection.normalDeparture)
    lateDeparture.set(state: collection.lateDeparture)
    departedFromRarely.set(state: collection.departedFromRarely)
    departedFromSometimes.set(state: collection.departedFromSometimes)
    departedFromOften.set(state: collection.departedFromOften)

    atPlace.set(state: collection.atPlace)
    atPlaceEarly.set(state: collection.atPlaceEarly)
    atPlaceNormalTime.set(state: collection.atPlaceNormalTime)
    atPlaceLate.set(state: collection.atPlaceLate)

    atPlaceNormalDuration.set(state: collection.atPlaceNormalDuration)
    atPlaceLonger.set(state: collection.atPlaceLonger)

    atPlaceRarely.set(state: collection.atPlaceRarely)
    atPlaceSometimes.set(state: collection.atPlaceSometimes)
    atPlaceOften.set(state: collection.atPlaceOften)

    onTrip.set(state: collection.onTrip)

    stationary.set(state: collection.stationary)
    moving.set(state: collection.moving)
    walking.set(state: collection.walking)
    running.set(state: collection.running)
    cycling.set(state: collection.cycling)
    automotive.set(state: collection.automotive)

    weekend.set(state: collection.weekend)

    morning.set(state: collection.morning)
    afternoon.set(state: collection.afternoon)
    evening.set(state: collection.evening)
    night.set(state: collection.night)

    foreground.set(state: collection.foreground)
    background.set(state: collection.background)

    pluggedIn.set(state: collection.pluggedIn)

    onWifi.set(state: collection.onWifi)
  }

  func update() {
    let featureState: FeatureState = instance.featureManager.state

    arrival.update(featureState.arrivalNormality.state)
    earlyArrival.update(featureState.arrivalNormality.state)
    normalArrival.update(featureState.arrivalNormality.state)
    lateArrival.update(featureState.arrivalNormality.state)
    arrivedAtRarely.update(featureState.placeRankInboundTransitionsPercentile.state)
    arrivedAtSometimes.update(featureState.placeRankInboundTransitionsPercentile.state)
    arrivedAtOften.update(featureState.placeRankInboundTransitionsPercentile.state)

    homeCycle.update(featureState.homeCycle.state)
    workCycle.update(featureState.workCycle.state)

    departure.update(featureState.departureNormality.state)
    earlyDeparture.update(featureState.departureNormality.state)
    normalDeparture.update(featureState.departureNormality.state)
    lateDeparture.update(featureState.departureNormality.state)
    departedFromRarely.update(featureState.placeRankOutboundTransitionsPercentile.state)
    departedFromSometimes.update(featureState.placeRankOutboundTransitionsPercentile.state)
    departedFromOften.update(featureState.placeRankOutboundTransitionsPercentile.state)

    atPlace.update(featureState.placeNormality.state)
    atPlaceEarly.update(featureState.placeNormality.state)
    atPlaceNormalTime.update(featureState.placeNormality.state)
    atPlaceLate.update(featureState.placeNormality.state)

    atPlaceNormalDuration.update(featureState.placeDurationNormality.state)
    atPlaceLonger.update(featureState.placeDurationNormality.state)

    atPlaceRarely.update(featureState.rankTotalDurationPercentile.state)
    atPlaceSometimes.update(featureState.rankTotalDurationPercentile.state)
    atPlaceOften.update(featureState.rankTotalDurationPercentile.state)

    onTrip.update(featureState.departureNormality.state)

    stationary.update(featureState.activity.state)
    moving.update(featureState.activity.state)
    walking.update(featureState.activity.state)
    running.update(featureState.activity.state)
    cycling.update(featureState.activity.state)
    automotive.update(featureState.activity.state)

    weekend.update(featureState.isWeekend.state)

    morning.update(featureState.partOfDay.state)
    afternoon.update(featureState.partOfDay.state)
    evening.update(featureState.partOfDay.state)
    night.update(featureState.partOfDay.state)

    foreground.update(featureState.application.state)
    background.update(featureState.application.state)

    pluggedIn.update(featureState.battery.state)

    onWifi.update(featureState.wifi.state)

    toCollection()
    if let collection = collection {
      instance.realmMapper.write(collection)
    }
  }

  func toCollection() {
    // TODO: add non-tradition contexts here? e.g, optimized?
    collection = ContextStateCollection(id: "context_state",
                                        arrival: arrival.state.value,
                                        earlyArrival: earlyArrival.state.value,
                                        normalArrival: normalArrival.state.value,
                                        lateArrival: lateArrival.state.value,
                                        arrivedAtRarely: arrivedAtRarely.state.value,
                                        arrivedAtSometimes: arrivedAtSometimes.state.value,
                                        arrivedAtOften: arrivedAtOften.state.value,
                                        departure: departure.state.value,
                                        earlyDeparture: earlyDeparture.state.value,
                                        normalDeparture: normalDeparture.state.value,
                                        lateDeparture: lateDeparture.state.value,
                                        departedFromRarely: departedFromRarely.state.value,
                                        departedFromSometimes: departedFromSometimes.state.value,
                                        departedFromOften: departedFromOften.state.value,
                                        atPlace: atPlace.state.value,
                                        atPlaceEarly: atPlaceEarly.state.value,
                                        atPlaceNormalTime: atPlaceNormalTime.state.value,
                                        atPlaceLate: atPlaceLate.state.value,
                                        atPlaceNormalDuration: atPlaceNormalDuration.state.value,
                                        atPlaceLonger: atPlaceLonger.state.value,
                                        atPlaceRarely: atPlaceRarely.state.value,
                                        atPlaceSometimes: atPlaceSometimes.state.value,
                                        atPlaceOften: atPlaceOften.state.value,
                                        onTrip: onTrip.state.value,
                                        homeCycle: homeCycle.state.value,
                                        workCycle: workCycle.state.value,
                                        onWifi: onWifi.state.value,
                                        pluggedIn: pluggedIn.state.value,
                                        stationary: stationary.state.value,
                                        moving: moving.state.value,
                                        walking: walking.state.value,
                                        running: running.state.value,
                                        cycling: cycling.state.value,
                                        automotive: automotive.state.value,
                                        weekend: weekend.state.value,
                                        morning: morning.state.value,
                                        afternoon: afternoon.state.value,
                                        evening: evening.state.value,
                                        night: night.state.value,
                                        foreground: foreground.state.value,
                                        background: background.state.value)
  }

  func match(context: Context) -> ContextMatch {
    switch context {
    case .any:
      return ContextMatch(result: true)

    case .optimized(let event):
      let match = ContextMatch()
      if let prediction = instance.featureManager.state.eventContextInterpreter.state.value?.0 {
        match.result = prediction.events.contains(event)
      }
      return match

    case .tracked(let event, let conditions):
      let match = ContextMatch(result: instance.customEventsSketch.match(conditions: conditions,
                                                                         forEventName: event))
      return match

    case .arrivedAt(let type, let conditions):
      let match = arrival.match(type: type)
      guard match.result else {
        return match
      }
      
      // Check count-based conditions
      guard instance.transitionsSketch.match(conditions: conditions,
                                             forAssociation: arrival.state.value?.place.id,
                                             incoming: true) else {
        return ContextMatch()
      }

      for condition in conditions {
        switch condition {
        case .normalTime:
          guard normalArrival.match(type: type).result else {
            return ContextMatch()
          }
        case .earlierThanNormal:
          guard earlyArrival.match(type: type).result else {
            return ContextMatch()
          }
        case .laterThanNormal:
          guard lateArrival.match(type: type).result else {
            return ContextMatch()
          }
        case .lowFrequency:
          guard arrivedAtRarely.match(type: type).result else {
            return ContextMatch()
          }
        case .mediumFrequency:
          guard arrivedAtSometimes.match(type: type).result else {
            return ContextMatch()
          }
        case .highFrequency:
          guard arrivedAtOften.match(type: type).result else {
            return ContextMatch()
          }
        default:
          break
        }
      }
      return match

    case .willArriveAt(let type, let inFutureInterval):
      let match = ContextMatch()

      // See if there's a match in the home cycle
      let fromHomeMatch = homeCycle.match(type: type, interval: inFutureInterval)
      if fromHomeMatch.result {
        match.result = true
      }
      for (key, val) in fromHomeMatch.info {
        match.info[key] = val
      }

      // See if there's a match in the work cycle
      let fromWorkMatch = workCycle.match(type: type, interval: inFutureInterval)
      if fromWorkMatch.result {
        match.result = true
      }
      for (key, val) in fromWorkMatch.info {
        match.info[key] = val
      }

      return match

    case .departedFrom(let type, let conditions):
      let match = departure.match(type: type)
      guard match.result else {
        return match
      }
      
      // Check count-based conditions
      guard instance.transitionsSketch.match(conditions: conditions,
                                             forAssociation: departure.state.value?.place.id,
                                             incoming: false) else {
        return ContextMatch()
      }

      for condition in conditions {
        switch condition {
        case .normalTime:
          guard normalDeparture.match(type: type).result else {
            return ContextMatch()
          }
        case .earlierThanNormal:
          guard earlyDeparture.match(type: type).result else {
            return ContextMatch()
          }
        case .laterThanNormal:
          guard lateDeparture.match(type: type).result else {
            return ContextMatch()
          }
        case .lowFrequency:
          guard departedFromRarely.match(type: type).result else {
            return ContextMatch()
          }
        case .mediumFrequency:
          guard departedFromSometimes.match(type: type).result else {
            return ContextMatch()
          }
        case .highFrequency:
          guard departedFromOften.match(type: type).result else {
            return ContextMatch()
          }
        default:
          break
        }
      }
      return match

    case .atPlace(let type, let conditions):
      let match = atPlace.match(type: type)
      guard match.result else {
        return match
      }

      // Check count-based conditions
      guard instance.checkInSketch.match(conditions: conditions,
                                         forAssociation: atPlace.state.value?.place.id) else {
        return ContextMatch()
      }

      for condition in conditions {
        switch condition {
        case .normalDuration:
          guard atPlaceNormalDuration.match(type: type).result else {
            return ContextMatch()
          }
        case .longerThanNormal:
          guard atPlaceLonger.match(type: type).result else {
            return ContextMatch()
          }
        case .normalTime:
          guard atPlaceNormalTime.match(type: type).result else {
            return ContextMatch()
          }
        case .earlierThanNormal:
          guard atPlaceEarly.match(type: type).result else {
            return ContextMatch()
          }
        case .laterThanNormal:
          guard atPlaceLate.match(type: type).result else {
            return ContextMatch()
          }
        case .lowFrequency:
          guard atPlaceRarely.match(type: type).result else {
            return ContextMatch()
          }
        case .mediumFrequency:
          guard atPlaceSometimes.match(type: type).result else {
            return ContextMatch()
          }
        case .highFrequency:
          guard atPlaceOften.match(type: type).result else {
            return ContextMatch()
          }
        default:
          break
        }
      }
      return match

    case .notAtPlace(let type):
      return ContextMatch(result: !atPlace.match(type: type).result)

    case .onTrip(let type, let from, let to):
      return onTrip.match(type: type, from: from, to: to)

    case .onWifi:
      return onWifi.match()

    case .notOnWifi:
      return ContextMatch(result: !onWifi.match().result)

    case .pluggedIn:
      return pluggedIn.match()

    case .unplugged, .notPluggedIn:
      return ContextMatch(result: !pluggedIn.match().result)

    case .moving:
      return moving.match()

    case .notMoving:
      return stationary.match()

    case .walking:
      return walking.match()

    case .notWalking:
      return ContextMatch(result: !walking.match().result)

    case .running:
      return running.match()

    case .notRunning:
      return ContextMatch(result: !running.match().result)

    case .cycling:
      return cycling.match()

    case .notCycling:
      return ContextMatch(result: !cycling.match().result)

    case .automotive:
      return automotive.match()

    case .notAutomotive:
      return ContextMatch(result: !automotive.match().result)

    case .weekend, .notWeekday:
      return weekend.match()

    case .weekday, .notWeekend:
      return ContextMatch(result: !weekend.match().result)

    case .morning:
      return morning.match()

    case .notMorning:
      return ContextMatch(result: !morning.match().result)

    case .afternoon:
      return afternoon.match()

    case .notAfternoon:
      return ContextMatch(result: !afternoon.match().result)

    case .evening:
      return evening.match()

    case .notEvening:
      return ContextMatch(result: !evening.match().result)

    case .night:
      return night.match()

    case .notNight:
      return ContextMatch(result: !night.match().result)

    case .foreground:
      return foreground.match()

    case .background:
      return background.match()
    }
  }
}
