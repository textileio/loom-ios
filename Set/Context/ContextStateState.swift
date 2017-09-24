import UIKit
import RxSwift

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

  private let departure: DepartureContext
  private let earlyDeparture: EarlyDepartureContext
  private let normalDeparture: NormalDepartureContext
  private let lateDeparture: LateDepartureContext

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
    let featureState: FeatureState = instance.featureManager.state

    arrival = ArrivalContext()
      .input(featureState.arrivalNormality.state, disposedBy: disposeBag)
      .set(state: collection?.arrival)
    earlyArrival = EarlyArrivalContext()
      .input(featureState.arrivalNormality.state, disposedBy: disposeBag)
      .set(state: collection?.earlyArrival)
    normalArrival = NormalArrivalContext()
      .input(featureState.arrivalNormality.state, disposedBy: disposeBag)
      .set(state: collection?.normalArrival)
    lateArrival = LateArrivalContext()
      .input(featureState.arrivalNormality.state, disposedBy: disposeBag)
      .set(state: collection?.lateArrival)

    departure = DepartureContext()
      .input(featureState.departureNormality.state, disposedBy: disposeBag)
      .set(state: collection?.departure)
    earlyDeparture = EarlyDepartureContext()
      .input(featureState.departureNormality.state, disposedBy: disposeBag)
      .set(state: collection?.earlyDeparture)
    normalDeparture = NormalDepartureContext()
      .input(featureState.departureNormality.state, disposedBy: disposeBag)
      .set(state: collection?.normalDeparture)
    lateDeparture = LateDepartureContext()
      .input(featureState.departureNormality.state, disposedBy: disposeBag)
      .set(state: collection?.lateDeparture)

    atPlace = AtPlaceContext()
      .input(featureState.placeNormality.state, disposedBy: disposeBag)
      .set(state: collection?.atPlace)
    atPlaceEarly = AtPlaceEarlyContext()
      .input(featureState.placeNormality.state, disposedBy: disposeBag)
      .set(state: collection?.atPlaceEarly)
    atPlaceNormalTime = AtPlaceNormalTimeContext()
      .input(featureState.placeNormality.state, disposedBy: disposeBag)
      .set(state: collection?.atPlaceNormalTime)
    atPlaceLate = AtPlaceLateContext()
      .input(featureState.placeNormality.state, disposedBy: disposeBag)
      .set(state: collection?.atPlaceLate)

    atPlaceNormalDuration = AtPlaceNormalDurationContext()
      .input(featureState.placeDurationNormality.state, disposedBy: disposeBag)
      .set(state: collection?.atPlaceNormalDuration)
    atPlaceLonger = AtPlaceLongerContext()
      .input(featureState.placeDurationNormality.state, disposedBy: disposeBag)
      .set(state: collection?.atPlaceLonger)

    atPlaceRarely = AtPlaceRarelyContext()
      .input(featureState.rankTotalDurationPercentile.state, disposedBy: disposeBag)
      .set(state: collection?.atPlaceRarely)
    atPlaceSometimes = AtPlaceSometimesContext()
      .input(featureState.rankTotalDurationPercentile.state, disposedBy: disposeBag)
      .set(state: collection?.atPlaceSometimes)
    atPlaceOften = AtPlaceOftenContext()
      .input(featureState.rankTotalDurationPercentile.state, disposedBy: disposeBag)
      .set(state: collection?.atPlaceOften)

    onTrip = OnTripContext()
      .input(featureState.departureNormality.state, disposedBy: disposeBag)
      .set(state: collection?.onTrip)

    stationary = StationaryContext()
      .input(featureState.activity.state, disposedBy: disposeBag)
      .set(state: collection?.stationary)
    moving = MovingContext()
      .input(featureState.activity.state, disposedBy: disposeBag)
      .set(state: collection?.moving)
    walking = WalkingContext()
      .input(featureState.activity.state, disposedBy: disposeBag)
      .set(state: collection?.walking)
    running = RunningContext()
      .input(featureState.activity.state, disposedBy: disposeBag)
      .set(state: collection?.running)
    cycling = CyclingContext()
      .input(featureState.activity.state, disposedBy: disposeBag)
      .set(state: collection?.cycling)
    automotive = AutomotiveContext()
      .input(featureState.activity.state, disposedBy: disposeBag)
      .set(state: collection?.automotive)

    weekend = WeekendContext()
      .input(featureState.isWeekend.state, disposedBy: disposeBag)
      .set(state: collection?.weekend)

    morning = MorningContext()
      .input(featureState.partOfDay.state, disposedBy: disposeBag)
      .set(state: collection?.morning)
    afternoon = AfternoonContext()
      .input(featureState.partOfDay.state, disposedBy: disposeBag)
      .set(state: collection?.afternoon)
    evening = EveningContext()
      .input(featureState.partOfDay.state, disposedBy: disposeBag)
      .set(state: collection?.evening)
    night = NightContext()
      .input(featureState.partOfDay.state, disposedBy: disposeBag)
      .set(state: collection?.night)

    foreground = ForegroundContext()
      .input(featureState.application.state, disposedBy: disposeBag)
      .set(state: collection?.foreground)
    background = BackgroundContext()
      .input(featureState.application.state, disposedBy: disposeBag)
      .set(state: collection?.background)

    pluggedIn = PluggedInContext()
      .input(featureState.battery.state, disposedBy: disposeBag)
      .set(state: collection?.pluggedIn)

    onWifi = OnWifiContext()
      .input(featureState.wifi.state, disposedBy: disposeBag)
      .set(state: collection?.onWifi)

    latestCollection.value = collection
  }

  func update() {
    latestCollection.value = toCollection()
  }

  func toCollection() -> ContextStateCollection {
    return ContextStateCollection(id: "context_state",
                                  created: now,
                                  arrival: arrival.state.value,
                                  earlyArrival: earlyArrival.state.value,
                                  normalArrival: normalArrival.state.value,
                                  lateArrival: lateArrival.state.value,
                                  departure: departure.state.value,
                                  earlyDeparture: earlyDeparture.state.value,
                                  normalDeparture: normalDeparture.state.value,
                                  lateDeparture: lateDeparture.state.value,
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

  func match(context: Context) -> Bool {
    switch context {

    case .any:
      return true

    case .optimized(let event):
      return matchOptimized(event: event)

    case .tracked(let event, let conditions):
      // For now, only consider count-based and any* conditions
      guard let events = instance.customEventsSketch,
            let histogram = events.find(byEventName: event)
        else {
        return false
      }
      let results = conditions.map { matchTracked(histogram, condition: $0) }
      return !results.contains(false)

    case .arrivedAt(let type, let conditions):
      guard arrival.match(type: type) else {
        return false
      }

      for condition in conditions {
        switch condition {
        case .normalTime:
          guard normalArrival.match(type: type) else {
            return false
          }
        case .earlierThanNormal:
          guard earlyArrival.match(type: type) else {
            return false
          }
        case .laterThanNormal:
          guard lateArrival.match(type: type) else {
            return false
          }
        default: // Ignore duration and frequency conditions
          break
        }
      }
      return true

    case .departedFrom(let type, let conditions):
      guard departure.match(type: type) else {
        return false
      }

      for condition in conditions {
        switch condition {
        case .normalTime:
          guard normalDeparture.match(type: type) else {
            return false
          }
        case .earlierThanNormal:
          guard earlyDeparture.match(type: type) else {
            return false
          }
        case .laterThanNormal:
          guard lateDeparture.match(type: type) else {
            return false
          }
        default: // Ignore duration and frequency conditions
          break
        }
      }
      return true

    case .atPlace(let type, let conditions):
      guard atPlace.match(type: type) else {
        return false
      }

      for condition in conditions {
        switch condition {
        case .normalDuration:
          guard atPlaceNormalDuration.match(type: type) else {
            return false
          }
        case .longerThanNormal:
          guard atPlaceLonger.match(type: type) else {
            return false
          }
        case .normalTime:
          guard atPlaceNormalTime.match(type: type) else {
            return false
          }
        case .earlierThanNormal:
          guard atPlaceEarly.match(type: type) else {
            return false
          }
        case .laterThanNormal:
          guard atPlaceLate.match(type: type) else {
            return false
          }
        case .lowFrequency:
          guard atPlaceRarely.match(type: type) else {
            return false
          }
        case .mediumFrequency:
          guard atPlaceSometimes.match(type: type) else {
            return false
          }
        case .highFrequency:
          guard atPlaceOften.match(type: type) else {
            return false
          }
        case .lessThan, .lessThanOrEqualTo, .equalTo, .greaterThan, .greaterThanOrEqualTo:
          guard let place = atPlace.state.value?.place,
                matchPlaceCount(place: place, condition: condition) else {
            return false
          }
        default:
          break
        }
      }
      return true

    case .notAtPlace(let type):
      return !atPlace.match(type: type)

    case .onTrip(let type, let from, let to):
      return onTrip.match(type: type, from: from, to: to)

    case .onWifi:
      return onWifi.match()

    case .notOnWifi:
      return !onWifi.match()

    case .pluggedIn:
      return pluggedIn.match()

    case .unplugged, .notPluggedIn:
      return !pluggedIn.match()

    case .moving:
      return moving.match()

    case .notMoving:
      return stationary.match()

    case .walking:
      return walking.match()

    case .notWalking:
      return !walking.match()

    case .running:
      return running.match()

    case .notRunning:
      return !running.match()

    case .cycling:
      return cycling.match()

    case .notCycling:
      return !cycling.match()

    case .automotive:
      return automotive.match()

    case .notAutomotive:
      return !automotive.match()

    case .weekend, .notWeekday:
      return weekend.match()

    case .weekday, .notWeekend:
      return !weekend.match()

    case .morning:
      return morning.match()

    case .notMorning:
      return !morning.match()

    case .afternoon:
      return afternoon.match()

    case .notAfternoon:
      return !afternoon.match()

    case .evening:
      return evening.match()

    case .notEvening:
      return !evening.match()

    case .night:
      return night.match()

    case .notNight:
      return !night.match()

    case .foreground:
      return foreground.match()

    case .background:
      return background.match()
    }
  }

  private func matchPlaceCount(place: Place, condition: Condition) -> Bool {
    guard let checkIns = instance.checkInSketch.find(byAssociation: place.id)
      else {
      return false
    }

    // TODO: Include past interval
    switch condition {
    case let .lessThan(count, _):
      return checkIns.count < count

    case let .lessThanOrEqualTo(count, _):
      return checkIns.count <= count

    case let .equalTo(count, _):
      return checkIns.count == count

    case let .greaterThanOrEqualTo(count, _):
      return checkIns.count >= count

    case let .greaterThan(count, _):
      return checkIns.count > count

    default:
      return true
    }
  }

  private func matchOptimized(event: String) -> Bool {
    guard
      let eventContextPrediction = instance.eventContextPrediction.prediction.value
      else {
      return false
    }
    return eventContextPrediction.events.contains(event)
  }

  private func matchTracked(_ histogram: Histogram, condition: Condition) -> Bool {
    switch condition {
    case let .lessThan(count, interval):
      // We check for the number of events within the time interval since now - window
      let value = Date(timeIntervalSinceNow: -interval).timeIntervalSince1970
      // Compute difference between total count seen so far, and total count as of window time ago
      // Not the most efficient way to query the histogram, but until we are using a proper time-series data structure
      // it'll do just fine. It's only slow for extremely long time-series.
      let sum = histogram.count - Int(round(histogram.sum(value)))
      return sum < count

    case let .lessThanOrEqualTo(count, interval):
      let value = Date(timeIntervalSinceNow: -interval).timeIntervalSince1970
      let sum = histogram.count - Int(round(histogram.sum(value)))
      return sum <= count

    case let .equalTo(count, interval):
      let value = Date(timeIntervalSinceNow: -interval).timeIntervalSince1970
      let sum = histogram.count - Int(round(histogram.sum(value)))
      return sum == count

    case let .greaterThanOrEqualTo(count, interval):
      let value = Date(timeIntervalSinceNow: -interval).timeIntervalSince1970
      let sum = histogram.count - Int(round(histogram.sum(value)))
      return sum >= count

    case let .greaterThan(count, interval):
      let value = Date(timeIntervalSinceNow: -interval).timeIntervalSince1970
      let sum = histogram.count - Int(round(histogram.sum(value)))
      return sum > count

    case .any, .anyTime, .anyDuration, .anyFrequency:
      return true

    // Currently, we don't match on anything other than anys and conditionals (>, <, etc)
    // This means something like .tracked(conditions: [.highFrequency]) will always return false for now...
    default:
      return false
    }
  }

}
