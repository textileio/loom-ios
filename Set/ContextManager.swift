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

  /// Unregisters a ContextHandler. After unregistering, the associated callback will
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

  /// Unregisters all registered ContextHandlers and their associatecd callbacks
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

  /// Returns a Bool indicating whether or not the provides contexts are currenty matched.
  ///
  /// - Parameter context: Context list to match against
  func match(context: [Context]) -> Bool {
    guard let state = latestStateCollection.value else { return false }

    for entry in context {
      switch entry {

      case .any:
        break

      case .arrivedAt(let type):
        guard
          let place = state.arrival?.place,
          match(placeType: type, place: place)
          else { return false }

      case .departedFrom(let type):
        guard
          let place = state.departure?.place,
          match(placeType: type, place: place)
          else { return false }

      case let .onTrip(type, from, to):
        guard
          let trip = state.trip?.trip,
          match(tripType: type, from: from, to: to, trip: trip)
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

      case .notReachable:
        guard state.reachable == nil else { return false }

      case .pluggedIn:
        guard state.pluggedIn != nil else { return false }

      case .notPluggedIn:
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

      case .weekend:
        guard state.weekend != nil else { return false }

      case .notWeekend:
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
    let lastState = latestStateCollection.value
    var arrival: PlaceContextState?
    var departure: PlaceContextState?
    let trip: TripContextState? = nil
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
    var arrivalEnd: Date?
    if let setArrival = SetSDK.instance.checkOutIn.arrival.value,
       let arriveId = setArrival.id,
       let place = SetSDK.instance.placesSketch.find(byId: arriveId) {
      arrivalEnd = setArrival.end
      let place = Place(id: place.id,
                        location: CLLocationCoordinate2D(latitude: place.median[1],
                                                         longitude: place.median[0]),
                        label: place.label)
      arrival = PlaceContextState(name: "arrival", bounds: .current(start: setArrival.start, end: nil), confidence: 1, place: place)
    }

    var departureEnd: Date?
    if let setDeparture = SetSDK.instance.checkOutIn.departure.value,
       let departureId = setDeparture.id,
       let place = SetSDK.instance.placesSketch.find(byId: departureId) {
      departureEnd = setDeparture.end
      let place = Place(id: place.id,
                        location: CLLocationCoordinate2D(latitude: place.median[1],
                                                         longitude: place.median[0]),
                        label: place.label)
      departure = PlaceContextState(name: "departure", bounds: .current(start: setDeparture.start, end: nil), confidence: 1, place: place)
    }

    // Ensure only either arrival or departure are present
    if let arrivalEnd = arrivalEnd, let departureEnd = departureEnd {
      if arrivalEnd.timeIntervalSince(departureEnd) > 0 {
        departure = nil
      } else {
        arrival = nil
      }
    }

    // TODO: Handle trip state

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

    // Update morning
    if let partOfDay = partOfDay, partOfDay.intVector[2] == 1 {
      let start: Date = lastState?.evening?.bounds.rawBounds.start ?? Date()
      evening = ContextState(name: "evening", bounds: .current(start: start, end: nil), confidence: 1)
    }

    // Update morning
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
                                                         departure: departure,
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

  private func match(placeType: PlaceType, place: Place) -> Bool {
    switch placeType {
    case .any: break
    case .location(let location):
      let coordinate = CLLocation(latitude: place.location.latitude, longitude: place.location.longitude)
      if location.distance(from: coordinate) > 100 {
        return false
      }
    case .home:
      if place.label != "home" {
        return false
      }
    case .work:
      if place.label != "work" {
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

      if match(context: handler.context) {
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
