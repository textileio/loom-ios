import Foundation
import RxSwift
import CoreLocation

internal final class ContextManager {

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

  init(stateCollection collection: ContextStateCollection? = nil, handlers: [ContextHandler] = []) {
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

  /// Un-registers a ContextHandler. After un-registering, the associated callback will
  /// no longer be called.
  ///
  /// - Parameter id: An id corresponding to the ContextHandler to be unregistered
  func unregisterHandler(withId id: String) {
    registry.removeValue(forKey: id)

    guard let handler = handlers[id] else { return }

    // Send removal update
    var update = SketchUpdate<ContextHandler>()
    update.removed.insert(handler)
    latestHandlerUpdate.value = update

    // Finally, remove the handler
    handlers.removeValue(forKey: id)
  }

  /// Un-registers all registered ContextHandlers and their associated callbacks
  func unregisterAllHandlers() {
    registry.removeAll()

    // Send removal updates
    for (_, handler) in handlers {
      var update = SketchUpdate<ContextHandler>()
      update.removed.insert(handler)
      latestHandlerUpdate.value = update
    }

    // Finally, remove all handlers
    handlers.removeAll()
  }

  /// Returns a Bool indicating whether or not the provided contexts are currently matched.
  ///
  /// - Parameters
  ///   - context: Context list to match against
  ///   - type: ContextHandlerType enum value specifying whether to match on _all_ or _any_ of the provided contexts
  func match(context: [Context], type: ContextHandlerType = .all) -> Bool {
    guard let state = latestStateCollection.value else { return false }

    // Boolean to allow us to easily short-circuit when type is .any
    var matchAny: Bool
    switch type {
    case .any:
      matchAny = true
    default:
      matchAny = false
    }

    for entry in context {
      switch entry {

      case .any:
        break

      case .arrivedAt(let type, let normality):
        switch normality {
        case .any:
          guard let place = state.arrival?.place, match(placeType: type, place: place)
            else { if matchAny { continue } else { return false } }
          if matchAny { return true }
        case .normal:
          guard let place = state.normalArrival?.place, match(placeType: type, place: place)
            else { if matchAny { continue } else { return false } }
          if matchAny { return true }
        case .earlierThanNormal:
          guard let place = state.earlyArrival?.place, match(placeType: type, place: place)
            else { if matchAny { continue } else { return false } }
          if matchAny { return true }
        case .laterThanNormal:
          guard let place = state.lateArrival?.place, match(placeType: type, place: place)
            else { if matchAny { continue } else { return false } }
          if matchAny { return true }
        }

      case .departedFrom(let type, let normality):
        switch normality {
        case .any:
          guard let place = state.departure?.place, match(placeType: type, place: place)
            else { if matchAny { continue } else { return false } }
          if matchAny { return true }
        case .normal:
          guard let place = state.normalDeparture?.place, match(placeType: type, place: place)
            else { if matchAny { continue } else { return false } }
          if matchAny { return true }
        case .earlierThanNormal:
          guard let place = state.earlyDeparture?.place, match(placeType: type, place: place)
            else { if matchAny { continue } else { return false } }
          if matchAny { return true }
        case .laterThanNormal:
          guard let place = state.lateDeparture?.place, match(placeType: type, place: place)
            else { if matchAny { continue } else { return false } }
          if matchAny { return true }
        }

      case .atPlace(let type, let timeNormality, let durationNormality):
        var timeOkay: Bool = false
        var durationOkay: Bool = false
        switch durationNormality {
        case .any:
          durationOkay = true
        case .normal:
          if let place = state.atPlaceNormalDuration?.place, match(placeType: type, place: place) {
            durationOkay = true
          }
        case .longerThanNormal:
          if let place = state.atPlaceLonger?.place, match(placeType: type, place: place) {
            durationOkay = true
          }
        }
        switch timeNormality {
        case .any:
          if let place = state.atPlace?.place, match(placeType: type, place: place) {
            timeOkay = true
          }
        case .normal:
          if let place = state.atPlaceNormalTime?.place, match(placeType: type, place: place) {
            timeOkay = true
          }
        case .earlierThanNormal:
          if let place = state.atPlaceEarly?.place, match(placeType: type, place: place) {
            timeOkay = true
          }
        case .laterThanNormal:
          if let place = state.atPlaceLate?.place, match(placeType: type, place: place) {
            timeOkay = true
          }
        }
        guard (timeOkay && durationOkay) else { return false }
        if matchAny { return true }

      case let .onTrip(type, from, to):
        guard let trip = state.trip?.trip, match(tripType: type, from: from, to: to, trip: trip)
          else { if matchAny { continue } else { return false } }
        if matchAny { return true }

      case .onWifi:
        guard state.wifi != nil else { if matchAny { continue } else { return false } }
        if matchAny { return true }

      case .notOnWifi:
        guard state.wifi == nil else { if matchAny { continue } else { return false } }
        if matchAny { return true }

      case .onCell:
        guard state.cell != nil else { if matchAny { continue } else { return false } }
        if matchAny { return true }

      case .notOnCell:
        guard state.cell == nil else { if matchAny { continue } else { return false } }
        if matchAny { return true }

      case .reachable:
        guard state.reachable != nil else { if matchAny { continue } else { return false } }
        if matchAny { return true }

      case .notReachable:
        guard state.reachable == nil else { if matchAny { continue } else { return false } }
        if matchAny { return true }

      case .pluggedIn:
        guard state.pluggedIn != nil else { if matchAny { continue } else { return false } }
        if matchAny { return true }

      case .notPluggedIn:
        guard state.pluggedIn == nil else { if matchAny { continue } else { return false } }
        if matchAny { return true }

      case .moving:
        guard state.moving != nil else { if matchAny { continue } else { return false } }
        if matchAny { return true }

      case .notMoving:
        guard state.moving == nil else { if matchAny { continue } else { return false } }
        if matchAny { return true }

      case .walking:
        guard state.walking != nil else { if matchAny { continue } else { return false } }
        if matchAny { return true }

      case .notWalking:
        guard state.walking == nil else { if matchAny { continue } else { return false } }
        if matchAny { return true }

      case .running:
        guard state.running != nil else { if matchAny { continue } else { return false } }
        if matchAny { return true }

      case .notRunning:
        guard state.running == nil else { if matchAny { continue } else { return false } }
        if matchAny { return true }

      case .cycling:
        guard state.cycling != nil else { if matchAny { continue } else { return false } }
        if matchAny { return true }

      case .notCycling:
        guard state.cycling == nil else { if matchAny { continue } else { return false } }
        if matchAny { return true }

      case .automotive:
        guard state.automotive != nil else { if matchAny { continue } else { return false } }
        if matchAny { return true }

      case .notAutomotive:
        guard state.automotive == nil else { if matchAny { continue } else { return false } }
        if matchAny { return true }

      case .weekend:
        guard state.weekend != nil else { if matchAny { continue } else { return false } }
        if matchAny { return true }

      case .notWeekend:
        guard state.weekend == nil else { if matchAny { continue } else { return false } }
        if matchAny { return true }

      case .morning:
        guard state.morning != nil else { if matchAny { continue } else { return false } }
        if matchAny { return true }

      case .notMorning:
        guard state.morning == nil else { if matchAny { continue } else { return false } }
        if matchAny { return true }

      case .afternoon:
        guard state.afternoon != nil else { if matchAny { continue } else { return false } }
        if matchAny { return true }

      case .notAfternoon:
        guard state.afternoon == nil else { if matchAny { continue } else { return false } }
        if matchAny { return true }

      case .evening:
        guard state.evening != nil else { if matchAny { continue } else { return false } }
        if matchAny { return true }

      case .notEvening:
        guard state.evening == nil else { if matchAny { continue } else { return false } }
        if matchAny { return true }

      case .night:
        guard state.night != nil else { if matchAny { continue } else { return false } }
        if matchAny { return true }

      case .notNight:
        guard state.night == nil else { if matchAny { continue } else { return false } }
        if matchAny { return true }

      case .foreground:
        guard state.foreground != nil else { if matchAny { continue } else { return false } }
        if matchAny { return true }

      case .background:
        guard state.background != nil else { if matchAny { continue } else { return false } }
        if matchAny { return true }
      }
    }
    if matchAny {
      // If we've made it here and we're matching anything, then we didn't match anything!
      return false
    } else {
      return true
    }
  }

  /// Generate current state from core and model output features.
  func next(_ features: [String : SetFeature]) {
    let lastState = latestStateCollection.value
    var arrival: PlaceContextState?
    var earlyArrival: PlaceContextState?
    var normalArrival: PlaceContextState?
    var lateArrival: PlaceContextState?
    var departure: PlaceContextState?
    var earlyDeparture: PlaceContextState?
    var normalDeparture: PlaceContextState?
    var lateDeparture: PlaceContextState?
    var atPlace: PlaceContextState?
    var atPlaceEarly: PlaceContextState?
    var atPlaceNormalTime: PlaceContextState?
    var atPlaceLate: PlaceContextState?
    var atPlaceNormalDuration: PlaceContextState?
    var atPlaceLonger: PlaceContextState?
    var trip: TripContextState?
    var wifi: ContextState?
    var cell: ContextState?
    var reachable: ContextState?
    var pluggedIn: ContextState?
    var stationary: ContextState?
    var moving: ContextState?
    var walking: ContextState?
    var running: ContextState?
    var cycling: ContextState?
    var automotive: ContextState?
    var weekend: ContextState?
    var morning: ContextState?
    var afternoon: ContextState?
    var evening: ContextState?
    var night: ContextState?
    var foreground: ContextState?
    var background: ContextState?

    // Handle place states
    if case .place(let place, let start, _) = SetSDK.instance.locationState.currentState.value {
      let place = Place(id: place.id,
                        location: CLLocationCoordinate2D(latitude: place.median[1],
                                                         longitude: place.median[0]),
                        label: place.label)

      // Update arrival
      arrival = PlaceContextState(name: "arrival", bounds: .current(start: start, end: nil), confidence: 1, place: place)

      // Handle arrival time normality
      let arrivalTiming = features[FeatureType.arrivalTiming.rawValue]

      // Update arrival time normality types
      if let arrivalTiming = arrivalTiming {
        if arrivalTiming.intVector[0] == 1 {
          let start: Date = lastState?.earlyArrival?.bounds.rawBounds.start ?? Date()
          earlyArrival = PlaceContextState(name: "earlyArrival", bounds: .current(start: start, end: nil), confidence: 1, place: place)
        } else if arrivalTiming.intVector[1] == 1 {
          let start: Date = lastState?.normalArrival?.bounds.rawBounds.start ?? Date()
          normalArrival = PlaceContextState(name: "normalArrival", bounds: .current(start: start, end: nil), confidence: 1, place: place)
        } else if arrivalTiming.intVector[2] == 1 {
          let start: Date = lastState?.lateArrival?.bounds.rawBounds.start ?? Date()
          lateArrival = PlaceContextState(name: "lateArrival", bounds: .current(start: start, end: nil), confidence: 1, place: place)
        }
      }

      // Update at place
      atPlace = PlaceContextState(name: "atPlace", bounds: .current(start: start, end: nil), confidence: 1, place: place)

      // Handle at place time normality
      let placeTimeNormality = features[FeatureType.placeTimeNormality.rawValue]

      // Update at place time normality types
      if let placeTimeNormality = placeTimeNormality {
        if placeTimeNormality.intVector[0] == 1 {
          let start: Date = lastState?.atPlaceEarly?.bounds.rawBounds.start ?? Date()
          atPlaceEarly = PlaceContextState(name: "atPlaceEarly", bounds: .current(start: start, end: nil), confidence: 1, place: place)
        } else if placeTimeNormality.intVector[1] == 1 {
          let start: Date = lastState?.atPlaceNormalTime?.bounds.rawBounds.start ?? Date()
          atPlaceNormalTime = PlaceContextState(name: "atPlaceNormalTime", bounds: .current(start: start, end: nil), confidence: 1, place: place)
        } else if placeTimeNormality.intVector[2] == 1 {
          let start: Date = lastState?.atPlaceLate?.bounds.rawBounds.start ?? Date()
          atPlaceLate = PlaceContextState(name: "atPlaceLate", bounds: .current(start: start, end: nil), confidence: 1, place: place)
        }
      }

      // Handle at place duration normality
      let isDwellingLonger = features[FeatureType.isDwellingLonger.rawValue]

      // Update at place duration normality types
      if let isDwellingLonger = isDwellingLonger, isDwellingLonger.intVector[0] == 0 {
        let start: Date = lastState?.atPlaceNormalDuration?.bounds.rawBounds.start ?? Date()
        atPlaceNormalDuration = PlaceContextState(name: "atPlaceNormalDuration", bounds: .current(start: start, end: nil), confidence: 1, place: place)
      } else {
        let start: Date = lastState?.atPlaceLonger?.bounds.rawBounds.start ?? Date()
        atPlaceLonger = PlaceContextState(name: "atPlaceLonger", bounds: .current(start: start, end: nil), confidence: 1, place: place)
      }

    }

    if case .trip(let start, let place, _) = SetSDK.instance.locationState.currentState.value {
      let place = Place(id: place.id,
                        location: CLLocationCoordinate2D(latitude: place.median[1],
                                                         longitude: place.median[0]),
                        label: place.label)

      // Update departure
      departure = PlaceContextState(name: "departure", bounds: .current(start: start, end: nil), confidence: 1, place: place)

      // Handle departure time normality
      let departureTiming = features[FeatureType.departureTiming.rawValue]

      // Update departure time normality types
      if let departureTiming = departureTiming {
        if departureTiming.intVector[0] == 1 {
          let start: Date = lastState?.earlyDeparture?.bounds.rawBounds.start ?? Date()
          earlyDeparture = PlaceContextState(name: "earlyDeparture", bounds: .current(start: start, end: nil), confidence: 1, place: place)
        } else if departureTiming.intVector[1] == 1 {
          let start: Date = lastState?.normalDeparture?.bounds.rawBounds.start ?? Date()
          normalDeparture = PlaceContextState(name: "normalDeparture", bounds: .current(start: start, end: nil), confidence: 1, place: place)
        } else if departureTiming.intVector[2] == 1 {
          let start: Date = lastState?.lateDeparture?.bounds.rawBounds.start ?? Date()
          lateDeparture = PlaceContextState(name: "lateDeparture", bounds: .current(start: start, end: nil), confidence: 1, place: place)
        }
      }

      // Update trip
      let tripMode: TripMode = TripMode(rawValue: SetSDK.instance.locationState.tripMonitor.pimaryMode.description) ?? .unknown
      let tripDistance = SetSDK.instance.locationState.tripMonitor.distance
      let currentTrip = Trip(id: UUID().uuidString, start: place, distance: tripDistance, mode: tripMode)
      trip = TripContextState(name: "trip", bounds: .current(start: start, end: nil), confidence: 1, trip: currentTrip)
    }

    // Handle network states
    let reachability = features[FeatureType.reachabilityState.rawValue]

    // Update wifi
    if let reachability = reachability, reachability.intVector[0] == 1 {
      let start: Date = lastState?.wifi?.bounds.rawBounds.start ?? Date()
      wifi = ContextState(name: "wifi", bounds: .current(start: start, end: nil), confidence: 1)
    }

    // Update cell
    if let reachability = reachability, reachability.intVector[1] == 1 {
      let start: Date = lastState?.cell?.bounds.rawBounds.start ?? Date()
      cell = ContextState(name: "cell", bounds: .current(start: start, end: nil), confidence: 1)
    }

    // Update reachable
    if let reachability = reachability, reachability.intVector[0] == 1 || reachability.intVector[1] == 1 {
      let start: Date = lastState?.reachable?.bounds.rawBounds.start ?? Date()
      reachable = ContextState(name: "reachable", bounds: .current(start: start, end: nil), confidence: 1)
    }

    // Handle battery states
    let battery = features[FeatureType.batteryState.rawValue]

    // Update pluggedIn
    if let battery = battery, battery.intVector[2] == 1 || battery.intVector[3] == 1 {
      let start: Date = lastState?.pluggedIn?.bounds.rawBounds.start ?? Date()
      pluggedIn = ContextState(name: "pluggedIn", bounds: .current(start: start, end: nil), confidence: 1)
    }

    // Handle activity states
    let activity = features[FeatureType.activityState.rawValue]

    // Update stationary
    if let activity = activity, activity.intVector[0] == 1 {
      let start: Date = lastState?.stationary?.bounds.rawBounds.start ?? Date()
      stationary = ContextState(name: "stationary", bounds: .current(start: start, end: nil), confidence: 1)
    }

    // Update moving
    if let activity = activity, activity.intVector[0] == 0 {
      let start: Date = lastState?.moving?.bounds.rawBounds.start ?? Date()
      moving = ContextState(name: "moving", bounds: .current(start: start, end: nil), confidence: 1)
    }

    // Update walking
    if let activity = activity, activity.intVector[1] == 1 {
      let start: Date = lastState?.walking?.bounds.rawBounds.start ?? Date()
      walking = ContextState(name: "walking", bounds: .current(start: start, end: nil), confidence: 1)
    }

    // Update running
    if let activity = activity, activity.intVector[2] == 1 {
      let start: Date = lastState?.running?.bounds.rawBounds.start ?? Date()
      running = ContextState(name: "running", bounds: .current(start: start, end: nil), confidence: 1)
    }

    // Update automotive
    if let activity = activity, activity.intVector[3] == 1 {
      let start: Date = lastState?.automotive?.bounds.rawBounds.start ?? Date()
      automotive = ContextState(name: "automotive", bounds: .current(start: start, end: nil), confidence: 1)
    }

    // Update cycling
    if let activity = activity, activity.intVector[4] == 1 {
      let start: Date = lastState?.cycling?.bounds.rawBounds.start ?? Date()
      cycling = ContextState(name: "cycling", bounds: .current(start: start, end: nil), confidence: 1)
    }

    // Handle day of week states
    let isWeekend = features[FeatureType.isWeekend.rawValue]

    // Update weekend
    if let isWeekend = isWeekend, isWeekend.intVector[0] == 1 {
      let start: Date = lastState?.weekend?.bounds.rawBounds.start ?? Date()
      weekend = ContextState(name: "weekend", bounds: .current(start: start, end: nil), confidence: 1)
    }

    // Handle day of week states
    let partOfDay = features[FeatureType.partOfDay.rawValue]

    // Update morning
    if let partOfDay = partOfDay, partOfDay.intVector[0] == 1 {
      let start: Date = lastState?.morning?.bounds.rawBounds.start ?? Date()
      morning = ContextState(name: "morning", bounds: .current(start: start, end: nil), confidence: 1)
    }

    // Update afternoon
    if let partOfDay = partOfDay, partOfDay.intVector[1] == 1 {
      let start: Date = lastState?.afternoon?.bounds.rawBounds.start ?? Date()
      afternoon = ContextState(name: "afternoon", bounds: .current(start: start, end: nil), confidence: 1)
    }

    // Update evening
    if let partOfDay = partOfDay, partOfDay.intVector[2] == 1 {
      let start: Date = lastState?.evening?.bounds.rawBounds.start ?? Date()
      evening = ContextState(name: "evening", bounds: .current(start: start, end: nil), confidence: 1)
    }

    // Update night
    if let partOfDay = partOfDay, partOfDay.intVector[3] == 1 {
      let start: Date = lastState?.night?.bounds.rawBounds.start ?? Date()
      night = ContextState(name: "night", bounds: .current(start: start, end: nil), confidence: 1)
    }

    // Handle app state states
    let appInForeground = features[FeatureType.appInForeground.rawValue]

    // Update foreground
    if let appInForeground = appInForeground, appInForeground.intVector[0] == 1 {
      let start: Date = lastState?.foreground?.bounds.rawBounds.start ?? Date()
      foreground = ContextState(name: "foreground", bounds: .current(start: start, end: nil), confidence: 1)
    }

    // Update background
    if let appInForeground = appInForeground, appInForeground.intVector[0] == 0 {
      let start: Date = lastState?.background?.bounds.rawBounds.start ?? Date()
      background = ContextState(name: "background", bounds: .current(start: start, end: nil), confidence: 1)
    }

    latestStateCollection.value = ContextStateCollection(id: "context_state",
                                                         created: Date(),
                                                         arrival: arrival,
                                                         earlyArrival: earlyArrival,
                                                         normalArrival: normalArrival,
                                                         lateArrival: lateArrival,
                                                         departure: departure,
                                                         earlyDeparture: earlyDeparture,
                                                         normalDeparture: normalDeparture,
                                                         lateDeparture: lateDeparture,
                                                         atPlace: atPlace,
                                                         atPlaceEarly: atPlaceEarly,
                                                         atPlaceNormalTime: atPlaceNormalTime,
                                                         atPlaceLate: atPlaceLate,
                                                         atPlaceNormalDuration: atPlaceNormalDuration,
                                                         atPlaceLonger: atPlaceLonger,
                                                         trip: trip,
                                                         wifi: wifi,
                                                         cell: cell,
                                                         reachable: reachable,
                                                         pluggedIn: pluggedIn,
                                                         stationary: stationary,
                                                         moving: moving,
                                                         walking: walking,
                                                         running: running,
                                                         cycling: cycling,
                                                         automotive: automotive,
                                                         weekend: weekend,
                                                         morning: morning,
                                                         afternoon: afternoon,
                                                         evening: evening,
                                                         night: night,
                                                         foreground: foreground,
                                                         background: background)

    matchHandlers()
  }

  private func match(placeType: PlaceType, place: Place?) -> Bool {
    switch placeType {
    case .any: break
    case .location(let location):
      guard let place = place else { return false }
      let coordinate = CLLocation(latitude: place.location.latitude, longitude: place.location.longitude)
      if location.distance(from: coordinate) > 100 {
        return false
      }
    case .home:
      if place?.label != "home" {
        return false
      }
    case .work:
      if place?.label != "work" {
        return false
      }
    }
    return true
  }

  private func match(tripType: TripType, from: PlaceType, to: PlaceType, trip: Trip) -> Bool {
    guard
      match(placeType: from, place: trip.start),
      match(placeType: to, place: trip.end)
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
    let now = Date()

    // Check each handler for a current or delayed match
    for (id, handler) in handlers {
      var updated = handler

      if match(context: handler.context, type: handler.type) {
        updated.matchCount += 1

        // Handle timing
        switch handler.timing {
        case .upon:
          if updated.start == nil {
            // Start: Trigger start
            updated.start = now
            trigger(eventType: .start(state: state), handler: updated)
          }
          // Ongoing: Trigger data
          trigger(eventType: .data(bounds: .current(start: updated.start!, end: nil), state: state), handler: updated)

        case let .after(delay):
          if let notifyStartAfter = handler.notifyStartAfter, updated.start == nil {
            if now.timeIntervalSince(notifyStartAfter) > 0 {
              // Started: Trigger start
              updated.start = now
              trigger(eventType: .start(state: state), handler: updated)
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
          trigger(eventType: .end(state: state), handler: updated)
          // Send final data
          trigger(eventType: .data(bounds: .past(start: start, end: now), state: state), handler: updated)
        }

        // Reset
        updated.start = nil
        updated.notifyStartAfter = nil
      }

      // Send change update
      var update = SketchUpdate<ContextHandler>()
      update.changed.insert(updated)
      latestHandlerUpdate.value = update

      handlers[id] = updated
    }
  }

  private func trigger(eventType: EventType, handler: ContextHandler) {
    guard let callback = registry[handler.id] else { return }
    callback(ContextEvent(type: eventType, created: Date()))
  }
}
