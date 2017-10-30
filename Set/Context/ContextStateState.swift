import UIKit

internal final class ContextStateState: Updatable {

  private let instance: SetSDK
  private let disposeBag: DisposeBag = DisposeBag()

  lazy private(set) var collection: Observable<ContextStateCollection> = self.latestCollection
    .asObservable()
    .filter { $0 != nil }
    .map { $0! }
    .share()
  let latestCollection: Variable<ContextStateCollection?> = Variable(nil)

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

  init(instance: SetSDK, collection: ContextStateCollection? = nil) {
    self.instance = instance

    arrival = ArrivalContext().set(state: collection?.arrival)
    earlyArrival = EarlyArrivalContext().set(state: collection?.earlyArrival)
    normalArrival = NormalArrivalContext().set(state: collection?.normalArrival)
    lateArrival = LateArrivalContext().set(state: collection?.lateArrival)
    arrivedAtRarely = ArrivedAtRarelyContext().set(state: collection?.arrivedAtRarely)
    arrivedAtSometimes = ArrivedAtSometimesContext().set(state: collection?.arrivedAtSometimes)
    arrivedAtOften = ArrivedAtOftenContext().set(state: collection?.arrivedAtOften)

    homeCycle = CycleContext(name: "homeCycleContext").set(state: collection?.homeCycle)
    workCycle = CycleContext(name: "workCycleContext").set(state: collection?.workCycle)

    departure = DepartureContext().set(state: collection?.departure)
    earlyDeparture = EarlyDepartureContext().set(state: collection?.earlyDeparture)
    normalDeparture = NormalDepartureContext().set(state: collection?.normalDeparture)
    lateDeparture = LateDepartureContext().set(state: collection?.lateDeparture)
    departedFromRarely = DepartedFromRarelyContext().set(state: collection?.departedFromRarely)
    departedFromSometimes = DepartedFromSometimesContext().set(state: collection?.departedFromSometimes)
    departedFromOften = DepartedFromOftenContext().set(state: collection?.departedFromOften)

    atPlace = AtPlaceContext().set(state: collection?.atPlace)
    atPlaceEarly = AtPlaceEarlyContext().set(state: collection?.atPlaceEarly)
    atPlaceNormalTime = AtPlaceNormalTimeContext().set(state: collection?.atPlaceNormalTime)
    atPlaceLate = AtPlaceLateContext().set(state: collection?.atPlaceLate)

    atPlaceNormalDuration = AtPlaceNormalDurationContext().set(state: collection?.atPlaceNormalDuration)
    atPlaceLonger = AtPlaceLongerContext().set(state: collection?.atPlaceLonger)

    atPlaceRarely = AtPlaceRarelyContext().set(state: collection?.atPlaceRarely)
    atPlaceSometimes = AtPlaceSometimesContext().set(state: collection?.atPlaceSometimes)
    atPlaceOften = AtPlaceOftenContext().set(state: collection?.atPlaceOften)

    onTrip = OnTripContext().set(state: collection?.onTrip)

    stationary = StationaryContext().set(state: collection?.stationary)
    moving = MovingContext().set(state: collection?.moving)
    walking = WalkingContext().set(state: collection?.walking)
    running = RunningContext().set(state: collection?.running)
    cycling = CyclingContext().set(state: collection?.cycling)
    automotive = AutomotiveContext().set(state: collection?.automotive)

    weekend = WeekendContext().set(state: collection?.weekend)

    morning = MorningContext().set(state: collection?.morning)
    afternoon = AfternoonContext().set(state: collection?.afternoon)
    evening = EveningContext().set(state: collection?.evening)
    night = NightContext().set(state: collection?.night)

    foreground = ForegroundContext().set(state: collection?.foreground)
    background = BackgroundContext().set(state: collection?.background)

    pluggedIn = PluggedInContext().set(state: collection?.pluggedIn)

    onWifi = OnWifiContext().set(state: collection?.onWifi)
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

    latestCollection.value = toCollection()
  }

  func toCollection() -> ContextStateCollection {
    return ContextStateCollection(id: "context_state",
                                  created: now,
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

  func match(context: Context) -> (Bool, ContextEventInfo?) {
    switch context {

    case .any:
      return (true, nil)

    case .optimized(let event):
      guard let prediction = instance.eventContextInterpreter.state.value?.0 else {
        return (false, nil)
      }
      return (prediction.events.contains(event), nil)

    case .tracked(let event, let conditions):
      return (instance.customEventsSketch.match(conditions: conditions, forEventName: event), nil)

    case .arrivedAt(let type, let conditions):
      guard arrival.match(type: type) else {
        return (false, nil)
      }

      // TODO: Include count-based conditions
      // #249
      for condition in conditions {
        switch condition {
        case .normalTime:
          guard normalArrival.match(type: type) else {
            return (false, nil)
          }
        case .earlierThanNormal:
          guard earlyArrival.match(type: type) else {
            return (false, nil)
          }
        case .laterThanNormal:
          guard lateArrival.match(type: type) else {
            return (false, nil)
          }
        case .lowFrequency:
          guard arrivedAtRarely.match(type: type) else {
            return (false, nil)
          }
        case .mediumFrequency:
          guard arrivedAtSometimes.match(type: type) else {
            return (false, nil)
          }
        case .highFrequency:
          guard arrivedAtOften.match(type: type) else {
            return (false, nil)
          }
        default:
          break
        }
      }
      return (true, nil)

    case .willArriveAt(let type, let inFutureInterval):

      // See if there's a match in the home cycle
      let fromHome = homeCycle.match(type: type, interval: inFutureInterval)
      var info: [String : Any] = [:]
      if fromHome.0, let homeInfo = fromHome.1?.info {
        info[homeCycle.name] = homeInfo
      }

      // See if there's a match in the work cycle
      let fromWork = workCycle.match(type: type, interval: inFutureInterval)
      if fromWork.0, let workInfo = fromWork.1?.info {
        info[workCycle.name] = workInfo
      }

      // If either match, return all info
      guard info.count > 0 else {
        return (false, nil)
      }
      return (true, ContextEventInfo(key: "cycles", info: info))

    case .departedFrom(let type, let conditions):
      guard departure.match(type: type) else {
        return (false, nil)
      }

      // TODO: Include count-based conditions
      // #249
      for condition in conditions {
        switch condition {
        case .normalTime:
          guard normalDeparture.match(type: type) else {
            return (false, nil)
          }
        case .earlierThanNormal:
          guard earlyDeparture.match(type: type) else {
            return (false, nil)
          }
        case .laterThanNormal:
          guard lateDeparture.match(type: type) else {
            return (false, nil)
          }
        case .lowFrequency:
          guard departedFromRarely.match(type: type) else {
            return (false, nil)
          }
        case .mediumFrequency:
          guard departedFromSometimes.match(type: type) else {
            return (false, nil)
          }
        case .highFrequency:
          guard departedFromOften.match(type: type) else {
            return (false, nil)
          }
        default:
          break
        }
      }
      return (true, nil)

    case .atPlace(let type, let conditions):
      guard atPlace.match(type: type) else {
        return (false, nil)
      }

      // Check count-based conditions
      guard instance.checkInSketch.match(conditions: conditions,
                                         forAssociation: atPlace.state.value?.place.id) else {
        return (false, nil)
      }

      for condition in conditions {
        switch condition {
        case .normalDuration:
          guard atPlaceNormalDuration.match(type: type) else {
            return (false, nil)
          }
        case .longerThanNormal:
          guard atPlaceLonger.match(type: type) else {
            return (false, nil)
          }
        case .normalTime:
          guard atPlaceNormalTime.match(type: type) else {
            return (false, nil)
          }
        case .earlierThanNormal:
          guard atPlaceEarly.match(type: type) else {
            return (false, nil)
          }
        case .laterThanNormal:
          guard atPlaceLate.match(type: type) else {
            return (false, nil)
          }
        case .lowFrequency:
          guard atPlaceRarely.match(type: type) else {
            return (false, nil)
          }
        case .mediumFrequency:
          guard atPlaceSometimes.match(type: type) else {
            return (false, nil)
          }
        case .highFrequency:
          guard atPlaceOften.match(type: type) else {
            return (false, nil)
          }
        default:
          break
        }
      }
      return (true, nil)

    case .notAtPlace(let type):
      return (atPlace.match(type: type), nil)

    case .onTrip(let type, let from, let to):
      return onTrip.match(type: type, from: from, to: to)

    case .onWifi:
      return (onWifi.match(), nil)

    case .notOnWifi:
      return (!onWifi.match(), nil)

    case .pluggedIn:
      return (pluggedIn.match(), nil)

    case .unplugged, .notPluggedIn:
      return (!pluggedIn.match(), nil)

    case .moving:
      return (moving.match(), nil)

    case .notMoving:
      return (stationary.match(), nil)

    case .walking:
      return (walking.match(), nil)

    case .notWalking:
      return (!walking.match(), nil)

    case .running:
      return (running.match(), nil)

    case .notRunning:
      return (!running.match(), nil)

    case .cycling:
      return (cycling.match(), nil)

    case .notCycling:
      return (!cycling.match(), nil)

    case .automotive:
      return (automotive.match(), nil)

    case .notAutomotive:
      return (!automotive.match(), nil)

    case .weekend, .notWeekday:
      return (weekend.match(), nil)

    case .weekday, .notWeekend:
      return (!weekend.match(), nil)

    case .morning:
      return (morning.match(), nil)

    case .notMorning:
      return (!morning.match(), nil)

    case .afternoon:
      return (afternoon.match(), nil)

    case .notAfternoon:
      return (!afternoon.match(), nil)

    case .evening:
      return (evening.match(), nil)

    case .notEvening:
      return (!evening.match(), nil)

    case .night:
      return (night.match(), nil)

    case .notNight:
      return (!night.match(), nil)

    case .foreground:
      return (foreground.match(), nil)

    case .background:
      return (background.match(), nil)
    }
  }
}
