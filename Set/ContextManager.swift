import Foundation
import RxSwift
import CoreLocation

internal final class ContextManager {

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
    for (id, handler) in self.handlers where !newHandlerIds.contains(id) {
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
        guard let place = state.arrival?.place, match(placeType: type, place: place)
                else { return false }
        // All conditions _must_ be satisfied, so if any go unmet, we short-circuit out to false
        for condition in conditions {
          switch condition {
          case .normalTime:
            guard let place = state.normalArrival?.place, match(placeType: type, place: place)
              else { return false }
          case .earlierThanNormal:
            guard let place = state.earlyArrival?.place, match(placeType: type, place: place)
              else { return false }
          case .laterThanNormal:
            guard let place = state.lateArrival?.place, match(placeType: type, place: place)
              else { return false }
          default: // We ignore duration and frequency conditions, so default is any/anyTime
            guard let place = state.arrival?.place, match(placeType: type, place: place)
              else { return false }
          }
        }

      case .departedFrom(let type, let conditions):
        guard let place = state.departure?.place, match(placeType: type, place: place)
                else { return false }
        // All conditions _must_ be satisfied, so if any go unmet, we short-circuit out to false
        for condition in conditions {
          switch condition {
          case .normalTime:
            guard let place = state.normalDeparture?.place, match(placeType: type, place: place)
              else { return false }
          case .earlierThanNormal:
            guard let place = state.earlyDeparture?.place, match(placeType: type, place: place)
              else { return false }
          case .laterThanNormal:
            guard let place = state.lateDeparture?.place, match(placeType: type, place: place)
              else { return false }
          default: // We ignore duration and frequency conditions, so default is any/anyTime
            guard let place = state.departure?.place, match(placeType: type, place: place)
              else { return false }
          }
        }

      case .notAtPlace(let type):
        // TODO: Add condition processing?
        if let place = state.atPlace?.place, match(placeType: type, place: place) { return false }

      case .atPlace(let type, let conditions):
        guard let place = state.atPlace?.place, match(placeType: type, place: place)
                else { return false }
        // All conditions _must_ be satisfied, so if any go unmet, we short-circuit out to false
        for condition in conditions {
          switch condition {
          case .normalDuration:
            guard let place = state.atPlaceNormalDuration?.place, match(placeType: type, place: place)
              else { return false }
          case .longerThanNormal:
            guard let place = state.atPlaceLonger?.place, match(placeType: type, place: place)
              else { return false }
          case .normalTime:
            guard let place = state.atPlaceNormalTime?.place, match(placeType: type, place: place)
              else { return false }
          case .earlierThanNormal:
            guard let place = state.atPlaceEarly?.place, match(placeType: type, place: place)
              else { return false }
          case .laterThanNormal:
            guard let place = state.atPlaceLate?.place, match(placeType: type, place: place)
              else { return false }
          case .lowFrequency:
            guard let place = state.atPlaceRarely?.place, match(placeType: type, place: place)
              else { return false }
          case .mediumFrequency:
            guard let place = state.atPlaceSometimes?.place, match(placeType: type, place: place)
              else { return false }
          case .highFrequency:
            guard let place = state.atPlaceOften?.place, match(placeType: type, place: place)
              else { return false }
          case .lessThan, .lessThanOrEqualTo, .equalTo, .greaterThan, .greaterThanOrEqualTo:
            guard let place = state.atPlace?.place, matchPlaceCount(place: place, condition: condition)
              else { return false }
          default: // Default is .any{Time, Duration, Frequency}
            guard let place = state.atPlace?.place, match(placeType: .any, place: place)
              else { return false }
          }
        }

      case let .onTrip(type, from, to):
        guard let trip = state.trip?.trip, match(tripType: type, from: from, to: to, trip: trip)
          else { return false }

      case .onWifi:
        guard state.wifi != nil else { return false }

      case .notOnWifi:
        guard state.wifi == nil else { return false }

      case .onCell:
        guard state.cell != nil else { return false }

      case .notOnCell:
        guard state.cell == nil else { return false }

      case .reachable:
        guard state.reachable != nil else { return false }

      case .notReachable, .unreachable:
        guard state.reachable == nil else { return false }

      case .pluggedIn:
        guard state.pluggedIn != nil else { return false }

      case .unplugged, .notPluggedIn:
        guard state.pluggedIn == nil else { return false }

      case .moving:
        guard state.moving != nil else { return false }

      case .notMoving:
        guard state.moving == nil else { return false }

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
  func next(_ features: [String : SetFeature]) {
    SetSDK.trackWithSegment(event: "ContextManager: next")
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
    var atPlaceRarely: PlaceContextState?
    var atPlaceSometimes: PlaceContextState?
    var atPlaceOften: PlaceContextState?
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

    let set = SetSDK.instance

    // Handle place states
    var id: String? = nil
    var location: CLLocationCoordinate2D? = nil
    var start: Date? = nil
    var isAtPlace: Bool = false // I'm sure there is a nicer/swiftyer way to do this..
    if set.locationEnabled.value, case .place(let cluster, let begin, _) = set.locationState.currentState.value {
      id = cluster.id
      location = CLLocationCoordinate2D(latitude: cluster.median[1], longitude: cluster.median[0])
      isAtPlace = true
      start = begin
    } else if case .place(let wifi, let begin, _) = set.wifiLocationState.currentState.value {
      id = wifi.id
      if let sketch = set.placesSketch, let clusterId = wifi.clusterId, let cluster = sketch.find(byId: clusterId) {
        location = CLLocationCoordinate2D(latitude: cluster.median[1], longitude: cluster.median[0])
      }
      isAtPlace = true
      start = begin
    }

    if isAtPlace, let start = start, let id = id {
      let label = set.labelsSketch.find(byAssociation: id).first.flatMap { $0.text }
      let place = Place(id: id, location: location, label: label)

      // Update arrival
      arrival = PlaceContextState(name: "arrival", bounds: .current(start: start, end: nil), confidence: 1, place: place)

      // Handle arrival time normality
      let arrivalTiming = features[FeatureType.arrivalTiming.rawValue]

      // Update arrival time normality types
      if let arrivalTiming = arrivalTiming {
        if arrivalTiming.intVector[0] == 1 {
          let start: Date = lastState?.earlyArrival?.bounds.rawBounds.start ?? now
          earlyArrival = PlaceContextState(name: "earlyArrival", bounds: .current(start: start, end: nil), confidence: 1, place: place)
        } else if arrivalTiming.intVector[1] == 1 {
          let start: Date = lastState?.normalArrival?.bounds.rawBounds.start ?? now
          normalArrival = PlaceContextState(name: "normalArrival", bounds: .current(start: start, end: nil), confidence: 1, place: place)
        } else if arrivalTiming.intVector[2] == 1 {
          let start: Date = lastState?.lateArrival?.bounds.rawBounds.start ?? now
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
          let start: Date = lastState?.atPlaceEarly?.bounds.rawBounds.start ?? now
          atPlaceEarly = PlaceContextState(name: "atPlaceEarly", bounds: .current(start: start, end: nil), confidence: 1, place: place)
        } else if placeTimeNormality.intVector[1] == 1 {
          let start: Date = lastState?.atPlaceNormalTime?.bounds.rawBounds.start ?? now
          atPlaceNormalTime = PlaceContextState(name: "atPlaceNormalTime", bounds: .current(start: start, end: nil), confidence: 1, place: place)
        } else if placeTimeNormality.intVector[2] == 1 {
          let start: Date = lastState?.atPlaceLate?.bounds.rawBounds.start ?? now
          atPlaceLate = PlaceContextState(name: "atPlaceLate", bounds: .current(start: start, end: nil), confidence: 1, place: place)
        }
      }

      // Handle at place duration normality
      let isDwellingLonger = features[FeatureType.isDwellingLonger.rawValue]

      // Update at place duration normality types
      if let isDwellingLonger = isDwellingLonger, isDwellingLonger.intVector[0] == 0 {
        let start: Date = lastState?.atPlaceNormalDuration?.bounds.rawBounds.start ?? now
        atPlaceNormalDuration = PlaceContextState(name: "atPlaceNormalDuration", bounds: .current(start: start, end: nil), confidence: 1, place: place)
      } else {
        let start: Date = lastState?.atPlaceLonger?.bounds.rawBounds.start ?? now
        atPlaceLonger = PlaceContextState(name: "atPlaceLonger", bounds: .current(start: start, end: nil), confidence: 1, place: place)
      }

      // Handle at place frequency conditions
      let rankTotalDurationPercentile = features[FeatureType.rankTotalDurationPercentile.rawValue]

      // Update at place frequency conditions
      if let rankTotalDurationPercentile = rankTotalDurationPercentile {
        if rankTotalDurationPercentile.vector[0] < 0.25 { // Lower percentile
          let start: Date = lastState?.atPlaceRarely?.bounds.rawBounds.start ?? now
          atPlaceRarely = PlaceContextState(name: "atPlaceRarely", bounds: .current(start: start, end: nil), confidence: 1, place: place)
        } else if rankTotalDurationPercentile.vector[0] < 0.75 {
          let start: Date = lastState?.atPlaceSometimes?.bounds.rawBounds.start ?? now
          atPlaceSometimes = PlaceContextState(name: "atPlaceSometimes", bounds: .current(start: start, end: nil), confidence: 1, place: place)
        } else {
          let start: Date = lastState?.atPlaceOften?.bounds.rawBounds.start ?? now
          atPlaceOften = PlaceContextState(name: "atPlaceOften", bounds: .current(start: start, end: nil), confidence: 1, place: place)
        }
      }

    }
    // Reset id and location information
    id = nil
    location = nil
    start = nil
    var isOnTrip: Bool = false
    if set.locationEnabled.value, case .trip(let begin, let cluster, _) = set.locationState.currentState.value {
      id = cluster.id
      location = CLLocationCoordinate2D(latitude: cluster.median[1], longitude: cluster.median[0])
      isOnTrip = true
      start = begin
    } else if case .trip(let begin, let wifi, _) = set.wifiLocationState.currentState.value {
      id = wifi.id
      if let sketch = set.placesSketch, let clusterId = wifi.clusterId, let cluster = sketch.find(byId: clusterId) {
        location = CLLocationCoordinate2D(latitude: cluster.median[1], longitude: cluster.median[0])
      }
      isOnTrip = true
      start = begin
    }

    if isOnTrip, let start = start, let id = id {
      let label = set.labelsSketch.find(byAssociation: id).first.flatMap { $0.text }
      let place = Place(id: id, location: location, label: label)

      // Update departure
      departure = PlaceContextState(name: "departure", bounds: .current(start: start, end: nil), confidence: 1, place: place)

      // Handle departure time normality
      let departureTiming = features[FeatureType.departureTiming.rawValue]

      // Update departure time normality types
      if let departureTiming = departureTiming {
        if departureTiming.intVector[0] == 1 {
          let start: Date = lastState?.earlyDeparture?.bounds.rawBounds.start ?? now
          earlyDeparture = PlaceContextState(name: "earlyDeparture", bounds: .current(start: start, end: nil), confidence: 1, place: place)
        } else if departureTiming.intVector[1] == 1 {
          let start: Date = lastState?.normalDeparture?.bounds.rawBounds.start ?? now
          normalDeparture = PlaceContextState(name: "normalDeparture", bounds: .current(start: start, end: nil), confidence: 1, place: place)
        } else if departureTiming.intVector[2] == 1 {
          let start: Date = lastState?.lateDeparture?.bounds.rawBounds.start ?? now
          lateDeparture = PlaceContextState(name: "lateDeparture", bounds: .current(start: start, end: nil), confidence: 1, place: place)
        }
      }

      // Update trip
      let tripMode: TripMode = TripMode(rawValue: set.locationState.tripMonitor.pimaryMode.description) ?? .unknown
      let tripDistance = set.locationState.tripMonitor.distance
      let tripId = lastState?.trip?.trip.id ?? UUID().uuidString
      let currentTrip = Trip(id: tripId, start: place, distance: tripDistance, mode: tripMode)
      trip = TripContextState(name: "trip", bounds: .current(start: start, end: nil), confidence: 1, trip: currentTrip)
    }

    // Handle network states
    let reachability = features[FeatureType.reachabilityState.rawValue]

    // Update wifi
    if let reachability = reachability, reachability.intVector[0] == 1 {
      let start: Date = lastState?.wifi?.bounds.rawBounds.start ?? now
      wifi = ContextState(name: "wifi", bounds: .current(start: start, end: nil), confidence: 1)
    }

    // Update cell
    if let reachability = reachability, reachability.intVector[1] == 1 {
      let start: Date = lastState?.cell?.bounds.rawBounds.start ?? now
      cell = ContextState(name: "cell", bounds: .current(start: start, end: nil), confidence: 1)
    }

    // Update reachable
    if let reachability = reachability, reachability.intVector[0] == 1 || reachability.intVector[1] == 1 {
      let start: Date = lastState?.reachable?.bounds.rawBounds.start ?? now
      reachable = ContextState(name: "reachable", bounds: .current(start: start, end: nil), confidence: 1)
    }

    // Handle battery states
    let battery = features[FeatureType.batteryState.rawValue]

    // Update pluggedIn
    if let battery = battery, battery.intVector[2] == 1 || battery.intVector[3] == 1 {
      let start: Date = lastState?.pluggedIn?.bounds.rawBounds.start ?? now
      pluggedIn = ContextState(name: "pluggedIn", bounds: .current(start: start, end: nil), confidence: 1)
    }

    // Handle activity states
    let activity = features[FeatureType.activityState.rawValue]

    // Update stationary
    if let activity = activity, activity.intVector[0] == 1 {
      let start: Date = lastState?.stationary?.bounds.rawBounds.start ?? now
      stationary = ContextState(name: "stationary", bounds: .current(start: start, end: nil), confidence: 1)
    }

    // Update moving
    if let activity = activity, activity.intVector[0] == 0 {
      let start: Date = lastState?.moving?.bounds.rawBounds.start ?? now
      moving = ContextState(name: "moving", bounds: .current(start: start, end: nil), confidence: 1)
    }

    // Update walking
    if let activity = activity, activity.intVector[1] == 1 {
      let start: Date = lastState?.walking?.bounds.rawBounds.start ?? now
      walking = ContextState(name: "walking", bounds: .current(start: start, end: nil), confidence: 1)
    }

    // Update running
    if let activity = activity, activity.intVector[2] == 1 {
      let start: Date = lastState?.running?.bounds.rawBounds.start ?? now
      running = ContextState(name: "running", bounds: .current(start: start, end: nil), confidence: 1)
    }

    // Update automotive
    if let activity = activity, activity.intVector[3] == 1 {
      let start: Date = lastState?.automotive?.bounds.rawBounds.start ?? now
      automotive = ContextState(name: "automotive", bounds: .current(start: start, end: nil), confidence: 1)
    }

    // Update cycling
    if let activity = activity, activity.intVector[4] == 1 {
      let start: Date = lastState?.cycling?.bounds.rawBounds.start ?? now
      cycling = ContextState(name: "cycling", bounds: .current(start: start, end: nil), confidence: 1)
    }

    // Handle day of week states
    let isWeekend = features[FeatureType.isWeekend.rawValue]

    // Update weekend
    if let isWeekend = isWeekend, isWeekend.intVector[0] == 1 {
      let start: Date = lastState?.weekend?.bounds.rawBounds.start ?? now
      weekend = ContextState(name: "weekend", bounds: .current(start: start, end: nil), confidence: 1)
    }

    // Handle part of day states
    let partOfDay = features[FeatureType.partOfDay.rawValue]

    // Update morning
    if let partOfDay = partOfDay, partOfDay.intVector[0] == 1 {
      let start: Date = lastState?.morning?.bounds.rawBounds.start ?? now
      morning = ContextState(name: "morning", bounds: .current(start: start, end: nil), confidence: 1)
    }

    // Update afternoon
    if let partOfDay = partOfDay, partOfDay.intVector[1] == 1 {
      let start: Date = lastState?.afternoon?.bounds.rawBounds.start ?? now
      afternoon = ContextState(name: "afternoon", bounds: .current(start: start, end: nil), confidence: 1)
    }

    // Update evening
    if let partOfDay = partOfDay, partOfDay.intVector[2] == 1 {
      let start: Date = lastState?.evening?.bounds.rawBounds.start ?? now
      evening = ContextState(name: "evening", bounds: .current(start: start, end: nil), confidence: 1)
    }

    // Update night
    if let partOfDay = partOfDay, partOfDay.intVector[3] == 1 {
      let start: Date = lastState?.night?.bounds.rawBounds.start ?? now
      night = ContextState(name: "night", bounds: .current(start: start, end: nil), confidence: 1)
    }

    // Handle app state states
    let appInForeground = features[FeatureType.appInForeground.rawValue]

    // Update foreground
    if let appInForeground = appInForeground, appInForeground.intVector[0] == 1 {
      let start: Date = lastState?.foreground?.bounds.rawBounds.start ?? now
      foreground = ContextState(name: "foreground", bounds: .current(start: start, end: nil), confidence: 1)
    }

    // Update background
    if let appInForeground = appInForeground, appInForeground.intVector[0] == 0 {
      let start: Date = lastState?.background?.bounds.rawBounds.start ?? now
      background = ContextState(name: "background", bounds: .current(start: start, end: nil), confidence: 1)
    }

    latestStateCollection.value = ContextStateCollection(id: "context_state",
                                                         created: now,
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
                                                         atPlaceRarely: atPlaceRarely,
                                                         atPlaceSometimes: atPlaceSometimes,
                                                         atPlaceOften: atPlaceOften,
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

  private func matchPlaceCount(place: Place?, condition: Condition) -> Bool {
    guard let place = place, let dwellTimes = SetSDK.instance.dwellTimesSketch.find(byAssociation: place.id)
            else { return false }
    switch condition {  // Currently we ignore interval...
    case let .lessThan(count, _):
      return dwellTimes.count < count

    case let .lessThanOrEqualTo(count, _):
      return dwellTimes.count <= count

    case let .equalTo(count, _):
      return dwellTimes.count == count

    case let .greaterThanOrEqualTo(count, _):
      return dwellTimes.count >= count

    case let .greaterThan(count, _):
      return dwellTimes.count > count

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

  private func match(placeType: PlaceType, place: Place?) -> Bool {
    switch placeType {
    case .any: break
    case .location(let target): // This should work whether we're on wifi or have gps location
      guard
        let place = place,
        let location = place.location // When on wifi, location might be null, in which case this will return false
      else { return false }
      let coordinate = CLLocation(latitude: location.latitude, longitude: location.longitude)
      if target.distance(from: coordinate) > 100 {
        return false
      }
    case .home:
      guard
        let place = place,
        let labels = SetSDK.instance.labelsSketch,
        labels.find(byText: "home", byAssociation: place.id).first != nil
      else { return false }
    case .work:
      guard
        let place = place,
        let labels = SetSDK.instance.labelsSketch,
        labels.find(byText: "work", byAssociation: place.id).first != nil
      else { return false }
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
    SetSDK.trackWithSegment(event: "ContextManager: matching")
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
        SetSDK.trackWithSegment(event: "ContextManager: matched: \(id)")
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
    SetSDK.trackWithSegment(event: "ContextManager: trigger: \(eventType.description)")
    latestEvent.value = event
  }
}
