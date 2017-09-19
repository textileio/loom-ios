import Foundation
import RxSwift
import CoreLocation

internal final class ContextManager: Updatable {

  lazy private(set) var events: Observable<ContextEvent> = self.latestEvent
    .asObservable()
    .filter { $0 != nil }
    .map { $0! }
    .share()
  let latestEvent: Variable<ContextEvent?> = Variable(nil)

  lazy private(set) var stateCollection: Observable<ContextStateCollection> = self.latestStateCollection
    .asObservable()
    .filter { $0 != nil }
    .map { $0! }
    .share()
  let latestStateCollection: Variable<ContextStateCollection?> = Variable(nil)

  private var registry: [String : ((ContextEvent) -> Void)] = [:]

  private(set) var handlers: [String : ContextHandler] = [:]
  lazy private(set) var handlerUpdates: Observable<SketchUpdate<ContextHandler>> = self.latestHandlerUpdate
    .asObservable()
    .filter { $0 != nil }
    .map { $0! }
    .share()
  private let latestHandlerUpdate: Variable<SketchUpdate<ContextHandler>?> = Variable(nil)

  private let instance: SetSDK
  private let disposeBag: DisposeBag = DisposeBag()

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

//  private let onTrip: OnTripContext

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

  init(instance: SetSDK = SetSDK.instance, stateCollection collection: ContextStateCollection? = nil, handlers: [ContextHandler] = []) {
    self.instance = instance

    arrival = ArrivalContext()
      .input(instance.featureManager.state.arrivalNormality.state, disposedBy: disposeBag)
    earlyArrival = EarlyArrivalContext()
      .input(instance.featureManager.state.arrivalNormality.state, disposedBy: disposeBag)
    normalArrival = NormalArrivalContext()
      .input(instance.featureManager.state.arrivalNormality.state, disposedBy: disposeBag)
    lateArrival = LateArrivalContext()
      .input(instance.featureManager.state.arrivalNormality.state, disposedBy: disposeBag)

    departure = DepartureContext()
      .input(instance.featureManager.state.departureNormality.state, disposedBy: disposeBag)
    earlyDeparture = EarlyDepartureContext()
      .input(instance.featureManager.state.departureNormality.state, disposedBy: disposeBag)
    normalDeparture = NormalDepartureContext()
      .input(instance.featureManager.state.departureNormality.state, disposedBy: disposeBag)
    lateDeparture = LateDepartureContext()
      .input(instance.featureManager.state.departureNormality.state, disposedBy: disposeBag)

    atPlace = AtPlaceContext()
      .input(instance.featureManager.state.placeNormality.state, disposedBy: disposeBag)
    atPlaceEarly = AtPlaceEarlyContext()
      .input(instance.featureManager.state.placeNormality.state, disposedBy: disposeBag)
    atPlaceNormalTime = AtPlaceNormalTimeContext()
      .input(instance.featureManager.state.placeNormality.state, disposedBy: disposeBag)
    atPlaceLate = AtPlaceLateContext()
      .input(instance.featureManager.state.placeNormality.state, disposedBy: disposeBag)

    atPlaceNormalDuration = AtPlaceNormalDurationContext()
      .input(instance.featureManager.state.placeDurationNormality.state, disposedBy: disposeBag)
    atPlaceLonger = AtPlaceLongerContext()
      .input(instance.featureManager.state.placeDurationNormality.state, disposedBy: disposeBag)

    atPlaceRarely = AtPlaceRarelyContext()
      .input(instance.featureManager.state.rankTotalDurationPercentile.state, disposedBy: disposeBag)
    atPlaceSometimes = AtPlaceSometimesContext()
      .input(instance.featureManager.state.rankTotalDurationPercentile.state, disposedBy: disposeBag)
    atPlaceOften = AtPlaceOftenContext()
      .input(instance.featureManager.state.rankTotalDurationPercentile.state, disposedBy: disposeBag)

//  onTrip = OnTripContext()

    stationary = StationaryContext()
      .input(instance.featureManager.state.activity.state, disposedBy: disposeBag)
    moving = MovingContext()
      .input(instance.featureManager.state.activity.state, disposedBy: disposeBag)
    walking = WalkingContext()
      .input(instance.featureManager.state.activity.state, disposedBy: disposeBag)
    running = RunningContext()
      .input(instance.featureManager.state.activity.state, disposedBy: disposeBag)
    cycling = CyclingContext()
      .input(instance.featureManager.state.activity.state, disposedBy: disposeBag)
    automotive = AutomotiveContext()
      .input(instance.featureManager.state.activity.state, disposedBy: disposeBag)

    weekend = WeekendContext()
      .input(instance.featureManager.state.isWeekend.state, disposedBy: disposeBag)

    morning = MorningContext()
      .input(instance.featureManager.state.partOfDay.state, disposedBy: disposeBag)
    afternoon = AfternoonContext()
      .input(instance.featureManager.state.partOfDay.state, disposedBy: disposeBag)
    evening = EveningContext()
      .input(instance.featureManager.state.partOfDay.state, disposedBy: disposeBag)
    night = NightContext()
      .input(instance.featureManager.state.partOfDay.state, disposedBy: disposeBag)

    foreground = ForegroundContext()
      .input(instance.featureManager.state.application.state, disposedBy: disposeBag)
    background = BackgroundContext()
      .input(instance.featureManager.state.application.state, disposedBy: disposeBag)

    pluggedIn = PluggedInContext()
      .input(instance.featureManager.state.battery.state, disposedBy: disposeBag)

    onWifi = OnWifiContext()
      .input(instance.featureManager.state.wifi.state, disposedBy: disposeBag)

    latestStateCollection.value = collection
    for handler in handlers {
      self.handlers[handler.id] = handler
    }
  }

  /// Registers a ContextHandler describing conditions when met, will notify the caller
  /// by calling callback. Registering a ContextHandler with an id that has already
  /// been registered will replace the previously registered ContextHandler and callback.
  ///
  /// - Parameters:
  ///   - handler: A ContextHandler
  ///   - callback: Closure that will be called with ContextEvent(s)
  func registerHandler(handler: ContextHandler, with callback: @escaping (ContextEvent) -> Void) {
    registry[handler.id] = callback

    // Add the handler if it hasn't already been added from init
    // (This allows us to maintain history for this context via realm)
    if handlers[handler.id] == nil {
      handlers[handler.id] = handler

      // Send addition update
      var update = SketchUpdate<ContextHandler>()
      update.added.insert(handler)
      latestHandlerUpdate.value = update
    }
  }

  /// Registers remote ContextHandlers describing conditions when met, will notify the caller
  /// by calling callback. Registering a ContextHandler with an id that has already
  /// been registered will replace the previously registered ContextHandler if it's updated field
  /// is greater than the existing one.
  ///
  /// - Parameters:
  ///   - handlers: ContextHandlers
  func registerRemoteHandlers(handlers: [ContextHandler]) {
    var update = SketchUpdate<ContextHandler>()

    // Handle deletions
    let newHandlerIds = handlers.map { $0.id }
    for (id, handler) in self.handlers where !newHandlerIds.contains(id) && handler.remote {
      self.handlers.removeValue(forKey: id)
      update.removed.insert(handler)
    }

    // Handle changes and additions
    for handler in handlers {
      if let existing = self.handlers[handler.id] {
        guard handler.updated > existing.updated else { continue }
        self.handlers[handler.id] = handler
        update.removed.insert(existing)
        update.added.insert(handler)
      } else {
        self.handlers[handler.id] = handler
        update.added.insert(handler)
      }
    }

    // Send update
    latestHandlerUpdate.value = update
  }

  /// Un-registers a ContextHandler. After un-registering, the associated callback will
  /// no longer be called.
  ///
  /// - Parameter id: An id corresponding to the ContextHandler to be unregistered
  func unregisterHandler(withId id: String) {
    registry.removeValue(forKey: id)

    guard let handler = handlers[id] else { return }

    // Remove the handler
    handlers.removeValue(forKey: id)

    // Send removal update
    var update = SketchUpdate<ContextHandler>()
    update.removed.insert(handler)
    latestHandlerUpdate.value = update
  }

  /// Un-registers all locally registered ContextHandlers and their associated callbacks
  func unregisterAllLocalHandlers() {

    // Gather local handler ids
    var localHandlerIds: [String] = []
    for (id, handler) in handlers where !handler.remote {
      localHandlerIds.append(id)
    }

    // Remove them from the registry and handlers
    for id in localHandlerIds {
      registry.removeValue(forKey: id)
      handlers.removeValue(forKey: id)

      // Send removal updates
      guard let handler = handlers[id] else { continue }
      var update = SketchUpdate<ContextHandler>()
      update.removed.insert(handler)
      latestHandlerUpdate.value = update
    }
  }

  /// Returns a Bool indicating whether or not the _any_ of the provided contexts are matched.
  ///
  /// - Parameter: context Context list to match against
  func matchAny(context: [Context]) -> Bool {
    return context.map { match(context: [$0]) }.contains(true)
  }

  /// Returns a Bool indicating whether or not _all_ of the provided contexts are matched.
  ///
  /// - Parameter: context Context list to match against
  func match(context: [Context]) -> Bool {
    guard let state = latestStateCollection.value else { return false }

    for entry in context {
      switch entry {

      case .any:
        break

      case .tracked(let event, let conditions):
        // For now, only consider count-based and any* conditions
        let results = conditions.map { matchTracked(event: event, condition: $0) }
        guard !results.contains(false) else { return false }

      case .arrivedAt(let type, let conditions):
        guard match(placeType: type, place: state.arrival?.place) else { return false }
        // All conditions _must_ be satisfied, so if any go unmet, we short-circuit out to false
        for condition in conditions {
          switch condition {
          case .normalTime:
            guard match(placeType: type, place: state.normalArrival?.place) else { return false }
          case .earlierThanNormal:
            guard match(placeType: type, place: state.earlyArrival?.place)  else { return false }
          case .laterThanNormal:
            guard match(placeType: type, place: state.lateArrival?.place) else { return false }
          default: // We ignore duration and frequency conditions, so default is any/anyTime
            break
          }
        }

      case .departedFrom(let type, let conditions):
        guard match(placeType: type, place: state.departure?.place) else { return false }
        // All conditions _must_ be satisfied, so if any go unmet, we short-circuit out to false
        for condition in conditions {
          switch condition {
          case .normalTime:
            guard match(placeType: type, place: state.normalDeparture?.place) else { return false }
          case .earlierThanNormal:
            guard match(placeType: type, place: state.earlyDeparture?.place) else { return false }
          case .laterThanNormal:
            guard match(placeType: type, place: state.lateDeparture?.place) else { return false }
          default: // We ignore duration and frequency conditions, so default is any/anyTime
            break
          }
        }

      case .notAtPlace(let type):
        // TODO: Add condition processing?
        if let place = state.atPlace?.place,
           match(placeType: type, place: place) {
          return false
        }

      case .atPlace(let type, let conditions):
        guard match(placeType: type, place: state.atPlace?.place) else { return false }
        // All conditions _must_ be satisfied, so if any go unmet, we short-circuit out to false
        for condition in conditions {
          switch condition {
          case .normalDuration:
            guard match(placeType: type, place: state.atPlaceNormalDuration?.place) else { return false }
          case .longerThanNormal:
            guard match(placeType: type, place: state.atPlaceLonger?.place) else { return false }
          case .normalTime:
            guard match(placeType: type, place: state.atPlaceNormalTime?.place) else { return false }
          case .earlierThanNormal:
            guard match(placeType: type, place: state.atPlaceEarly?.place) else { return false }
          case .laterThanNormal:
            guard match(placeType: type, place: state.atPlaceLate?.place) else { return false }
          case .lowFrequency:
            guard match(placeType: type, place: state.atPlaceRarely?.place) else { return false }
          case .mediumFrequency:
            guard match(placeType: type, place: state.atPlaceSometimes?.place) else { return false }
          case .highFrequency:
            guard match(placeType: type, place: state.atPlaceOften?.place) else { return false }
          case .lessThan, .lessThanOrEqualTo, .equalTo, .greaterThan, .greaterThanOrEqualTo:
            guard matchPlaceCount(place: state.atPlace?.place, condition: condition) else { return false }
          default: // Default is .any{Time, Duration, Frequency}
            break
          }
        }

      case let .onTrip(type, from, to):
        guard match(tripType: type, from: from, to: to, trip: state.trip?.trip) else { return false }

      case .onWifi:
        guard state.wifi != nil else { return false }

      case .notOnWifi:
        guard state.wifi == nil else { return false }

      case .pluggedIn:
        guard state.pluggedIn != nil else { return false }

      case .unplugged, .notPluggedIn:
        guard state.pluggedIn == nil else { return false }

      case .moving:
        guard state.moving != nil else { return false }

      case .notMoving:
        return false
//        guard stationaryContext.state.value == nil else { return false }

      case .walking:
        guard state.walking != nil else { return false }

      case .notWalking:
        guard state.walking == nil else { return false }

      case .running:
        guard state.running != nil else { return false }

      case .notRunning:
        guard state.running == nil else { return false }

      case .cycling:
        guard state.cycling != nil else { return false }

      case .notCycling:
        guard state.cycling == nil else { return false }

      case .automotive:
        guard state.automotive != nil else { return false }

      case .notAutomotive:
        guard state.automotive == nil else { return false }

      case .weekend, .notWeekday:
        guard state.weekend != nil else { return false }

      case .weekday, .notWeekend:
        guard state.weekend == nil else { return false }

      case .morning:
        guard state.morning != nil else { return false }

      case .notMorning:
        guard state.morning == nil else { return false }

      case .afternoon:
        guard state.afternoon != nil else { return false }

      case .notAfternoon:
        guard state.afternoon == nil else { return false }

      case .evening:
        guard state.evening != nil else { return false }

      case .notEvening:
        guard state.evening == nil else { return false }

      case .night:
        guard state.night != nil else { return false }

      case .notNight:
        guard state.night == nil else { return false }

      case .foreground:
        guard state.foreground != nil else { return false }

      case .background:
        guard state.background != nil else { return false }
      }
    }
    return true
  }

  /// Generate current state from core and model output features.
  func update() {

//    var arrival: PlaceContextState?
//    var earlyArrival: PlaceContextState?
//    var normalArrival: PlaceContextState?
//    var lateArrival: PlaceContextState?
//    var departure: PlaceContextState?
//    var earlyDeparture: PlaceContextState?
//    var normalDeparture: PlaceContextState?
//    var lateDeparture: PlaceContextState?
//    var atPlace: PlaceContextState?
//    var atPlaceEarly: PlaceContextState?
//    var atPlaceNormalTime: PlaceContextState?
//    var atPlaceLate: PlaceContextState?
//    var atPlaceNormalDuration: PlaceContextState?
//    var atPlaceLonger: PlaceContextState?
//    var atPlaceRarely: PlaceContextState?
//    var atPlaceSometimes: PlaceContextState?
//    var atPlaceOften: PlaceContextState?

//    var trip: TripContextState?
//    var wifi: ContextState?
//    var pluggedIn: ContextState?

//    var stationary: ContextState?
//    var moving: ContextState?
//    var walking: ContextState?
//    var running: ContextState?
//    var cycling: ContextState?
//    var automotive: ContextState?
//    var weekend: ContextState?
//    var morning: ContextState?
//    var afternoon: ContextState?
//    var evening: ContextState?
//    var night: ContextState?
//    var foreground: ContextState?
//    var background: ContextState?

//    // Handle place states
//    //---------------------------------------------------------------------------------------
//
//    if let currentPlace = getCurrentPlace() {
//      let label = SetSDK.instance.labelsSketch.find(byAssociation: currentPlace.id).first.flatMap { $0.text }
//      let place = Place(id: currentPlace.id, location: currentPlace.location, label: label)
//
//      // Update arrival
//      arrival = PlaceContextState(name: "arrival", bounds: .current(start: currentPlace.start, end: nil), confidence: 1, place: place)
//
//      // Update arrival time normality types
//      if let arrivalTiming = features[FeatureType.arrivalTiming.rawValue] {
//        if arrivalTiming.intVector[0] == 1 {
//          let start: Date = lastState?.earlyArrival?.bounds.rawBounds.start ?? now
//          earlyArrival = PlaceContextState(name: "earlyArrival", bounds: .current(start: start, end: nil), confidence: 1, place: place)
//        } else if arrivalTiming.intVector[1] == 1 {
//          let start: Date = lastState?.normalArrival?.bounds.rawBounds.start ?? now
//          normalArrival = PlaceContextState(name: "normalArrival", bounds: .current(start: start, end: nil), confidence: 1, place: place)
//        } else if arrivalTiming.intVector[2] == 1 {
//          let start: Date = lastState?.lateArrival?.bounds.rawBounds.start ?? now
//          lateArrival = PlaceContextState(name: "lateArrival", bounds: .current(start: start, end: nil), confidence: 1, place: place)
//        }
//      }
//
//      // Update at place
//      atPlace = PlaceContextState(name: "atPlace", bounds: .current(start: currentPlace.start, end: nil), confidence: 1, place: place)
//
//      // Update at place time normality types
//      if let placeTimeNormality = features[FeatureType.placeTimeNormality.rawValue] {
//        if placeTimeNormality.intVector[0] == 1 {
//          let start: Date = lastState?.atPlaceEarly?.bounds.rawBounds.start ?? now
//          atPlaceEarly = PlaceContextState(name: "atPlaceEarly", bounds: .current(start: start, end: nil), confidence: 1, place: place)
//        } else if placeTimeNormality.intVector[1] == 1 {
//          let start: Date = lastState?.atPlaceNormalTime?.bounds.rawBounds.start ?? now
//          atPlaceNormalTime = PlaceContextState(name: "atPlaceNormalTime", bounds: .current(start: start, end: nil), confidence: 1, place: place)
//        } else if placeTimeNormality.intVector[2] == 1 {
//          let start: Date = lastState?.atPlaceLate?.bounds.rawBounds.start ?? now
//          atPlaceLate = PlaceContextState(name: "atPlaceLate", bounds: .current(start: start, end: nil), confidence: 1, place: place)
//        }
//      }
//
//      // Update at place duration normality types
//      if let dwellDuration = features[FeatureType.dwellDuration.rawValue], dwellDuration.intVector[0] == 0 {
//        let start: Date = lastState?.atPlaceNormalDuration?.bounds.rawBounds.start ?? now
//        atPlaceNormalDuration = PlaceContextState(name: "atPlaceNormalDuration", bounds: .current(start: start, end: nil), confidence: 1, place: place)
//      } else {
//        let start: Date = lastState?.atPlaceLonger?.bounds.rawBounds.start ?? now
//        atPlaceLonger = PlaceContextState(name: "atPlaceLonger", bounds: .current(start: start, end: nil), confidence: 1, place: place)
//      }
//
//      // Update at place frequency conditions
//      if let rankTotalDurationPercentile = features[FeatureType.rankTotalDurationPercentile.rawValue] {
//        if rankTotalDurationPercentile.vector[0] < 0.25 { // Lower percentile
//          let start: Date = lastState?.atPlaceRarely?.bounds.rawBounds.start ?? now
//          atPlaceRarely = PlaceContextState(name: "atPlaceRarely", bounds: .current(start: start, end: nil), confidence: 1, place: place)
//        } else if rankTotalDurationPercentile.vector[0] < 0.75 {
//          let start: Date = lastState?.atPlaceSometimes?.bounds.rawBounds.start ?? now
//          atPlaceSometimes = PlaceContextState(name: "atPlaceSometimes", bounds: .current(start: start, end: nil), confidence: 1, place: place)
//        } else {
//          let start: Date = lastState?.atPlaceOften?.bounds.rawBounds.start ?? now
//          atPlaceOften = PlaceContextState(name: "atPlaceOften", bounds: .current(start: start, end: nil), confidence: 1, place: place)
//        }
//      }
//
//    }
//
//    // Handle trip states
//    //---------------------------------------------------------------------------------------
//
//    if let currentTrip = getCurrentTrip() {
//      let label = SetSDK.instance.labelsSketch.find(byAssociation: currentTrip.id).first.flatMap { $0.text }
//      let place = Place(id: currentTrip.id, location: currentTrip.location, label: label)
//
//      // Update departure
//      departure = PlaceContextState(name: "departure", bounds: .current(start: currentTrip.start, end: nil), confidence: 1, place: place)
//
//      // Handle departure time normality
//      let departureTiming = features[FeatureType.departureTiming.rawValue]
//
//      // Update departure time normality types
//      if let departureTiming = departureTiming {
//        if departureTiming.intVector[0] == 1 {
//          let start: Date = lastState?.earlyDeparture?.bounds.rawBounds.start ?? now
//          earlyDeparture = PlaceContextState(name: "earlyDeparture", bounds: .current(start: start, end: nil), confidence: 1, place: place)
//        } else if departureTiming.intVector[1] == 1 {
//          let start: Date = lastState?.normalDeparture?.bounds.rawBounds.start ?? now
//          normalDeparture = PlaceContextState(name: "normalDeparture", bounds: .current(start: start, end: nil), confidence: 1, place: place)
//        } else if departureTiming.intVector[2] == 1 {
//          let start: Date = lastState?.lateDeparture?.bounds.rawBounds.start ?? now
//          lateDeparture = PlaceContextState(name: "lateDeparture", bounds: .current(start: start, end: nil), confidence: 1, place: place)
//        }
//      }
//
//      // Update trip
//      let tripMode: TripMode = TripMode(rawValue: SetSDK.instance.locationState.tripMonitor.pimaryMode.description) ?? .unknown
//      let tripDistance = SetSDK.instance.locationState.tripMonitor.distance
//
//      // If place has a physical location, try predicting destination
//      if let fromLocation = place.location,
//         let predictedTrip = SetSDK.getDestination(from: fromLocation, atTime: currentTrip.start, depth: 1)?.first {
//        let actualTrip = Trip(id: predictedTrip.trip.id, start: place, distance: tripDistance, mode: tripMode)
//        trip = TripContextState(name: "trip", bounds: predictedTrip.bounds, confidence: predictedTrip.confidence, trip: actualTrip)
//      } else {
//        let tripId: String = lastState?.trip?.trip.id ?? UUID().uuidString
//        let actualTrip = Trip(id: tripId, start: place, distance: tripDistance, mode: tripMode)
//        trip = TripContextState(name: "trip", bounds: .current(start: currentTrip.start, end: nil), confidence: 1, trip: actualTrip)
//      }
//    }
//
//    // Handle network states
//    //---------------------------------------------------------------------------------------
//
//    // Update wifi
//    if case .place = SetSDK.instance.wifiLocationState.currentState.value {
//      let start: Date = lastState?.wifi?.bounds.rawBounds.start ?? now
//      wifi = ContextState(name: "wifi", bounds: .current(start: start, end: nil), confidence: 1)
//    }
//
//    // Handle battery states
//    //---------------------------------------------------------------------------------------
//
//    // Update pluggedIn
//    if let battery = features[FeatureType.batteryState.rawValue],
//       battery.intVector[2] == 1 || battery.intVector[3] == 1 {
//      let start: Date = lastState?.pluggedIn?.bounds.rawBounds.start ?? now
//      pluggedIn = ContextState(name: "pluggedIn", bounds: .current(start: start, end: nil), confidence: 1)
//    }
//
//    // Handle activity states
//    //---------------------------------------------------------------------------------------
//
//    if let activity = features[FeatureType.activityState.rawValue] {
//
//      // Update stationary
//      if activity.intVector[0] == 1 {
//        let start: Date = lastState?.stationary?.bounds.rawBounds.start ?? now
//        stationary = ContextState(name: "stationary", bounds: .current(start: start, end: nil), confidence: 1)
//      }
//
//      // Update moving
//      if activity.intVector[0] == 0 {
//        let start: Date = lastState?.moving?.bounds.rawBounds.start ?? now
//        moving = ContextState(name: "moving", bounds: .current(start: start, end: nil), confidence: 1)
//      }
//
//      // Update walking
//      if activity.intVector[1] == 1 {
//        let start: Date = lastState?.walking?.bounds.rawBounds.start ?? now
//        walking = ContextState(name: "walking", bounds: .current(start: start, end: nil), confidence: 1)
//      }
//
//      // Update running
//      if activity.intVector[2] == 1 {
//        let start: Date = lastState?.running?.bounds.rawBounds.start ?? now
//        running = ContextState(name: "running", bounds: .current(start: start, end: nil), confidence: 1)
//      }
//
//      // Update automotive
//      if activity.intVector[3] == 1 {
//        let start: Date = lastState?.automotive?.bounds.rawBounds.start ?? now
//        automotive = ContextState(name: "automotive", bounds: .current(start: start, end: nil), confidence: 1)
//      }
//
//      // Update cycling
//      if activity.intVector[4] == 1 {
//        let start: Date = lastState?.cycling?.bounds.rawBounds.start ?? now
//        cycling = ContextState(name: "cycling", bounds: .current(start: start, end: nil), confidence: 1)
//      }
//
//    }
//
//    // Handle day-of-week states
//    //---------------------------------------------------------------------------------------
//
//    // Update weekend
//    if let isWeekend = features[FeatureType.isWeekend.rawValue],
//       isWeekend.intVector[0] == 1 {
//      let start: Date = lastState?.weekend?.bounds.rawBounds.start ?? now
//      weekend = ContextState(name: "weekend", bounds: .current(start: start, end: nil), confidence: 1)
//    }
//
//    // Handle part-of-day states
//    //---------------------------------------------------------------------------------------
//
//    if let partOfDay = features[FeatureType.partOfDay.rawValue] {
//
//      // Update morning
//      if partOfDay.intVector[0] == 1 {
//        let start: Date = lastState?.morning?.bounds.rawBounds.start ?? now
//        morning = ContextState(name: "morning", bounds: .current(start: start, end: nil), confidence: 1)
//      }
//
//      // Update afternoon
//      if partOfDay.intVector[1] == 1 {
//        let start: Date = lastState?.afternoon?.bounds.rawBounds.start ?? now
//        afternoon = ContextState(name: "afternoon", bounds: .current(start: start, end: nil), confidence: 1)
//      }
//
//      // Update evening
//      if partOfDay.intVector[2] == 1 {
//        let start: Date = lastState?.evening?.bounds.rawBounds.start ?? now
//        evening = ContextState(name: "evening", bounds: .current(start: start, end: nil), confidence: 1)
//      }
//
//      // Update night
//      if partOfDay.intVector[3] == 1 {
//        let start: Date = lastState?.night?.bounds.rawBounds.start ?? now
//        night = ContextState(name: "night", bounds: .current(start: start, end: nil), confidence: 1)
//      }
//
//    }
//
//    // Handle app-state states
//    //---------------------------------------------------------------------------------------
//
//    if let appInForeground = features[FeatureType.appInForeground.rawValue] {
//
//      // Update foreground
//      if appInForeground.intVector[0] == 1 {
//        let start: Date = lastState?.foreground?.bounds.rawBounds.start ?? now
//        foreground = ContextState(name: "foreground", bounds: .current(start: start, end: nil), confidence: 1)
//      }
//
//      // Update background
//      if appInForeground.intVector[0] == 0 {
//        let start: Date = lastState?.background?.bounds.rawBounds.start ?? now
//        background = ContextState(name: "background", bounds: .current(start: start, end: nil), confidence: 1)
//      }
//
//    }

    latestStateCollection.value = ContextStateCollection(id: "context_state",
                                                         created: now,
//                                                         arrival: arrival,
//                                                         earlyArrival: earlyArrival,
//                                                         normalArrival: normalArrival,
//                                                         lateArrival: lateArrival,
//                                                         departure: departure,
//                                                         earlyDeparture: earlyDeparture,
//                                                         normalDeparture: normalDeparture,
//                                                         lateDeparture: lateDeparture,
//                                                         atPlace: atPlace,
//                                                         atPlaceEarly: atPlaceEarly,
//                                                         atPlaceNormalTime: atPlaceNormalTime,
//                                                         atPlaceLate: atPlaceLate,
//                                                         atPlaceNormalDuration: atPlaceNormalDuration,
//                                                         atPlaceLonger: atPlaceLonger,
//                                                         atPlaceRarely: atPlaceRarely,
//                                                         atPlaceSometimes: atPlaceSometimes,
//                                                         atPlaceOften: atPlaceOften,
//                                                         trip: trip,
//                                                         wifi: wifi,
//                                                         pluggedIn: pluggedIn,
                                                         stationary: stationary.state.value,
//                                                         moving: moving,
//                                                         walking: walking,
//                                                         running: running,
//                                                         cycling: cycling,
//                                                         automotive: automotive,
                                                         weekend: weekend.state.value
//                                                         morning: morning,
//                                                         afternoon: afternoon,
//                                                         evening: evening,
//                                                         night: night,
//                                                         foreground: foreground,
//                                                         background: background
    )

    matchHandlers()
  }

  private func getCurrentPlace() -> (id: String, start: Date, location: CLLocationCoordinate2D?)? {

    // First, check location-enabled place
    if SetSDK.instance.locationEnabled.value,
       case .place(let cluster, let begin, _) = SetSDK.instance.locationState.currentState.value {
      return (cluster.id, begin, CLLocationCoordinate2D(latitude: cluster.median[1], longitude: cluster.median[0]))
    }

    // Try to fallback to wifi-based place
    if !SetSDK.instance.locationEnabled.value,
      case .place(let wifi, let begin, _) = SetSDK.instance.wifiLocationState.currentState.value {
      var place: (String, Date, CLLocationCoordinate2D?) = (wifi.id, begin, nil)
      if let sketch = SetSDK.instance.placesSketch,
         let clusterId = wifi.clusterId,
         let cluster = sketch.find(byId: clusterId) {
        place.2 = CLLocationCoordinate2D(latitude: cluster.median[1], longitude: cluster.median[0])
      }
      return place
    }

    return nil
  }

  private func getCurrentTrip() -> (id: String, start: Date, location: CLLocationCoordinate2D?)? {

    // First, check location-enabled trip
    if SetSDK.instance.locationEnabled.value,
       case .trip(let begin, let cluster, _) = SetSDK.instance.locationState.currentState.value {
      return (cluster.id, begin, CLLocationCoordinate2D(latitude: cluster.median[1], longitude: cluster.median[0]))
    }

    // Try to fallback to wifi-based trip
    if !SetSDK.instance.locationEnabled.value,
      case .trip(let begin, let wifi, _) = SetSDK.instance.wifiLocationState.currentState.value {
      var trip: (String, Date, CLLocationCoordinate2D?) = (wifi.id, begin, nil)
      if let sketch = SetSDK.instance.placesSketch,
         let clusterId = wifi.clusterId,
         let cluster = sketch.find(byId: clusterId) {
        trip.2 = CLLocationCoordinate2D(latitude: cluster.median[1], longitude: cluster.median[0])
      }
      return trip
    }

    return nil
  }

  private func matchPlaceCount(place: Place?, condition: Condition) -> Bool {
    guard let place = place,
          let checkIns = SetSDK.instance.checkInSketch.find(byAssociation: place.id)
      else { return false }
    switch condition {  // Currently we ignore interval...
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
      // If we didn't catch any of the count-based conditions, just pass along as if it passed
      return true
    }
  }

  private func matchTracked(event: String, condition: Condition) -> Bool {
    guard let customEvents = SetSDK.instance.customEventsSketch,
          let eventHist = customEvents.find(byEventName: event),
          customEvents.histograms.count > 0
      else { return false }
    switch condition {
    case let .lessThan(count, interval):
      // We check for the number of events within the time interval since now - window
      let value = customEvents.valueOf(Date(timeIntervalSinceNow: -interval))
      // Compute difference between total count seen so far, and total count as of window time ago
      // Not the most efficient way to query the histogram, but until we are using a proper time-series data structure
      // it'll do just fine. It's only slow for extremely long time-series.
      let sum = eventHist.count - Int(round(eventHist.sum(value)))
      return sum < count

    case let .lessThanOrEqualTo(count, interval):
      let value = customEvents.valueOf(Date(timeIntervalSinceNow: -interval))
      let sum = eventHist.count - Int(round(eventHist.sum(value)))
      return sum <= count

    case let .equalTo(count, interval):
      let value = customEvents.valueOf(Date(timeIntervalSinceNow: -interval))
      let sum = eventHist.count - Int(round(eventHist.sum(value)))
      return sum == count

    case let .greaterThanOrEqualTo(count, interval):
      let value = customEvents.valueOf(Date(timeIntervalSinceNow: -interval))
      let sum = eventHist.count - Int(round(eventHist.sum(value)))
      return sum >= count

    case let .greaterThan(count, interval):
      let value = customEvents.valueOf(Date(timeIntervalSinceNow: -interval))
      let sum = eventHist.count - Int(round(eventHist.sum(value)))
      return sum > count

    case .any, .anyTime, .anyDuration, .anyFrequency:
      return true

    // Currently, we don't match on anything other than anys and conditionals (>, <, etc)
    // This means something like .tracked(conditions: [.highFrequency]) will always return false for now...
    default:
      return false
    }
  }

  private func match(placeType: PlaceType, place: Place?, ignoreNilPlaceWithAnyType: Bool = false) -> Bool {
    switch placeType {
    case .any:
      if ignoreNilPlaceWithAnyType {
        break
      }
      guard place != nil else { return false }
    case .location(let target): // This should work whether we're on wifi or have gps location
      // When on wifi, location might be null, in which case this will return false
      guard let place = place,
            let location = place.location else { return false }
      let coordinate = CLLocation(latitude: location.latitude, longitude: location.longitude)
      if target.distance(from: coordinate) > 100 {
        return false
      }
    case .home:
      guard let place = place,
            let labels = SetSDK.instance.labelsSketch,
            labels.find(byText: "home", byAssociation: place.id).first != nil
        else { return false }
    case .work:
      guard let place = place,
            let labels = SetSDK.instance.labelsSketch,
            labels.find(byText: "work", byAssociation: place.id).first != nil
        else { return false }
    }
    return true
  }

  private func match(tripType: TripType, from: PlaceType, to: PlaceType, trip: Trip?) -> Bool {
    guard let trip = trip,
          match(placeType: from, place: trip.start),
          match(placeType: to, place: trip.end, ignoreNilPlaceWithAnyType: true)
      else { return false }
    switch tripType {
    case .any: break
    case .walking:
      guard trip.mode == .walking else { return false }
    case .running:
      guard trip.mode == .running else { return false }
    case .cycling:
      guard trip.mode == .cycling else { return false }
    case .automotive:
      guard trip.mode == .automotive else { return false }
    }
    return true
  }

  private func matchHandlers() {
    guard let state = latestStateCollection.value else { return }

    // Check each handler for a current or delayed match
    for (id, handler) in handlers {
      var updated = handler

      // Depending on if handler is checking for any or all matches, we need to switch our matching test
      var hasMatch: Bool
      switch handler.type {
      case .any:
        hasMatch = matchAny(context: handler.context)
      default:
        hasMatch = match(context: handler.context)
      }

      if hasMatch {
        updated.matchCount += 1

        // Handle timing
        switch handler.timing {
        case .upon:
          if updated.start == nil {
            // Start: Trigger start
            updated.start = now
            trigger(eventType: .start(bounds: .current(start: updated.start!, end: nil), state: state), handler: updated)
            break
          }
          // Ongoing: Trigger data
          trigger(eventType: .data(bounds: .current(start: updated.start!, end: nil), state: state), handler: updated)

        case let .after(delay):
          if let notifyStartAfter = handler.notifyStartAfter, updated.start == nil {
            if now.timeIntervalSince(notifyStartAfter) > 0 {
              // Started: Trigger start
              updated.start = now
              trigger(eventType: .start(bounds: .current(start: updated.start!, end: nil), state: state), handler: updated)
              break
            }
          } else {
            // Set start notify after date
            updated.notifyStartAfter = now.addingTimeInterval(delay.rawValue)
          }
          if let start = updated.start {
            // Ongoing: Trigger data
            trigger(eventType: .data(bounds: .current(start: start, end: nil), state: state), handler: updated)
          }
        }
      } else {
        if let start = updated.start {
          // Ended: Trigger end
          trigger(eventType: .end(bounds: .past(start: start, end: now), state: state), handler: updated)
        }

        // Reset
        updated.start = nil
        updated.notifyStartAfter = nil
      }

      // Update the global handler reference
      handlers[id] = updated

      // Send change update
      var update = SketchUpdate<ContextHandler>()
      update.changed.insert(updated)
      latestHandlerUpdate.value = update
    }
  }

  private func trigger(eventType: EventType, handler: ContextHandler) {
    let event = ContextEvent(type: eventType, handlerId: handler.id, created: now)
    if let callback = registry[handler.id] {
      callback(event)
    }
    latestEvent.value = event
  }
}
