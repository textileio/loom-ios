import Foundation
import RxSwift
import CoreLocation

internal final class ContextManager {

  private(set) var state: [String : State] = [:]
  lazy private(set) var stateCollection: Observable<StateCollection> = self.latestStateCollection
    .asObservable()
    .filter { $0 != nil }
    .map { $0! }
    .share()
  let latestStateCollection: Variable<StateCollection?> = Variable(nil)

  private var registry: [String : (() -> Void)] = [:]

  private(set) var handlers: [String : ContextHandler] = [:]
  lazy private(set) var handlerUpdates: Observable<SketchUpdate<ContextHandler>> = self.latestHandlerUpdate
    .asObservable()
    .filter { $0 != nil }
    .map { $0! }
    .share()
  private let latestHandlerUpdate: Variable<SketchUpdate<ContextHandler>?> = Variable(nil)

  init(handlers: [ContextHandler]) {
    for handler in handlers {
      self.handlers[handler.id] = handler
    }
  }

  /// Registers a ContextHandler describing conditions when met, will notify the caller
  /// by calling callback. Registering a ContextHandler with an id that has already
  /// been registered will replace the previously registered ContextHandler and callback.
  ///
  /// - Parameters:
  ///   - id: A string identifier
  ///   - handler: A ContextHandler
  ///   - callback: Closure that will be called when the ContextHandler's context is matched
  func registerHandler(withId id: String, handler: ContextHandler, with callback: @escaping () -> Void) {
    registry[id] = callback

    // Add the handler if it hasn't already been added from init
    // (This allows us to maintain history for this context via realm)
    if handlers[id] == nil {
      handlers[id] = handler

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
    for entry in context {
      switch entry {

      case .arrivedAt(let type):
        guard
          let place = state["arrival"],
          match(placeType: type, state: place)
          else { return false }

      case .departedFrom(let type):
        guard
          let place = state["departure"],
          match(placeType: type, state: place)
          else { return false }

      case let .onTrip(type, from, to):
        guard
          let trip = state["trip"],
          match(tripType: type, from: from, to: to, state: trip)
          else { return false }

      case .onWifi:
        guard state["wifi"] != nil else { return false }

      case .notOnWifi:
        guard state["wifi"] == nil else { return false }

      case .onCell:
        guard state["cell"] != nil else { return false }

      case .notOnCell:
        guard state["cell"] == nil else { return false }

      case .reachable:
        guard state["reachable"] != nil else { return false }

      case .notReachable:
        guard state["reachable"] == nil else { return false }

      case .pluggedIn:
        guard state["pluggedIn"] != nil else { return false }

      case .notPluggedIn:
        guard state["pluggedIn"] == nil else { return false }

      case .moving:
        guard state["moving"] != nil else { return false }

      case .notMoving:
        guard state["moving"] == nil else { return false }

      case .walking:
        guard state["walking"] != nil else { return false }

      case .notWalking:
        guard state["walking"] == nil else { return false }

      case .running:
        guard state["running"] != nil else { return false }

      case .notRunning:
        guard state["running"] == nil else { return false }

      case .cycling:
        guard state["cycling"] != nil else { return false }

      case .notCycling:
        guard state["cycling"] == nil else { return false }

      case .automotive:
        guard state["automotive"] != nil else { return false }

      case .notAutomotive:
        guard state["automotive"] == nil else { return false }

      }
    }
    return true
  }

  /// Generate current state from core and model output features.
  func next(_ features: [String : SetFeature]) {

    // Handle place states
    if let arrival = SetSDK.instance.checkOutIn.arrival.value,
       let arriveId = arrival.id,
       let place = SetSDK.instance.placesSketch.find(byId: arriveId) {
      let place = Place(id: place.id,
                        location: CLLocationCoordinate2D(latitude: place.median[1],
                                                         longitude: place.median[0]),
                        label: place.label)
      state["arrival"] = .place(data: (place: place, bounds: .current(start: arrival.start, end: nil), confidence: 1))
    } else {
      state.removeValue(forKey: "arrival")
    }

    if let departure = SetSDK.instance.checkOutIn.departure.value,
       let departureId = departure.id,
       let place = SetSDK.instance.placesSketch.find(byId: departureId) {
      let place = Place(id: place.id,
                        location: CLLocationCoordinate2D(latitude: place.median[1],
                                                         longitude: place.median[0]),
                        label: place.label)
      state["departure"] = .place(data: (place: place, bounds: .current(start: departure.start, end: nil), confidence: 1))
    } else {
      state.removeValue(forKey: "departure")
    }

    // TODO: Handle trip state

    // Handle network states
    let reachability = features[FeatureType.reachabilityState.rawValue]

    // Update wifi
    if let reachability = reachability, reachability.intVector[0] == 1 {
      let start: Date = state["wifi"]?.bounds.rawBounds.start ?? Date()
      state["wifi"] = .wifi(bounds: .current(start: start, end: nil))
    } else {
      state.removeValue(forKey: "wifi")
    }

    // Update cell
    if let reachability = reachability, reachability.intVector[1] == 1 {
      let start: Date = state["cell"]?.bounds.rawBounds.start ?? Date()
      state["cell"] = .cell(bounds: .current(start: start, end: nil))
    } else {
      state.removeValue(forKey: "cell")
    }

    // Update reachable
    if let reachability = reachability, reachability.intVector[0] == 1 || reachability.intVector[1] == 1 {
      let start: Date = state["reachable"]?.bounds.rawBounds.start ?? Date()
      state["reachable"] = .reachable(bounds: .current(start: start, end: nil))
    } else {
      state.removeValue(forKey: "reachable")
    }

    // Handle battery states
    let battery = features[FeatureType.batteryState.rawValue]

    // Update pluggedIn
    if let battery = battery, battery.intVector[2] == 1 || battery.intVector[3] == 1 {
      let start: Date = state["plugged_in"]?.bounds.rawBounds.start ?? Date()
      state["plugged_in"] = .pluggedIn(bounds: .current(start: start, end: nil))
    } else {
      state.removeValue(forKey: "plugged_in")
    }

    // Handle activity states
    let activity = features[FeatureType.activityState.rawValue]

    // Update stationary
    if let activity = activity, activity.intVector[0] == 1 {
      let start: Date = state["stationary"]?.bounds.rawBounds.start ?? Date()
      state["stationary"] = .stationary(bounds: .current(start: start, end: nil))
    } else {
      state.removeValue(forKey: "stationary")
    }

    // Update moving
    if let activity = activity, activity.intVector[0] == 0 {
      let start: Date = state["moving"]?.bounds.rawBounds.start ?? Date()
      state["moving"] = .moving(bounds: .current(start: start, end: nil))
    } else {
      state.removeValue(forKey: "moving")
    }

    // Update walking
    if let activity = activity, activity.intVector[1] == 1 {
      let start: Date = state["walking"]?.bounds.rawBounds.start ?? Date()
      state["walking"] = .walking(bounds: .current(start: start, end: nil))
    } else {
      state.removeValue(forKey: "walking")
    }

    // Update running
    if let activity = activity, activity.intVector[2] == 1 {
      let start: Date = state["running"]?.bounds.rawBounds.start ?? Date()
      state["running"] = .running(bounds: .current(start: start, end: nil))
    } else {
      state.removeValue(forKey: "running")
    }

    // Update automotive
    if let activity = activity, activity.intVector[3] == 1 {
      let start: Date = state["automotive"]?.bounds.rawBounds.start ?? Date()
      state["automotive"] = .automotive(bounds: .current(start: start, end: nil))
    } else {
      state.removeValue(forKey: "automotive")
    }

    // Update cycling
    if let activity = activity, activity.intVector[4] == 1 {
      let start: Date = state["cycling"]?.bounds.rawBounds.start ?? Date()
      state["cycling"] = .cycling(bounds: .current(start: start, end: nil))
    } else {
      state.removeValue(forKey: "cycling")
    }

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

  private func match(placeType: PlaceType, state: State) -> Bool {
    switch state {
    case .place(let data):
      guard match(placeType: placeType, place: data.place) else {
        return false
      }
    default: return false
    }
    return true
  }

  private func match(tripType: TripType, from: PlaceType, to: PlaceType, state: State) -> Bool {
    switch state {
    case .trip(let data):
      guard
        match(placeType: from, place: data.trip.start),
        match(placeType: to, place: data.trip.end) else {
        return false
      }
      switch tripType {
      case .any: break
      case .walking:
        guard data.trip.mode == .walking else { return false }
      case .running:
        guard data.trip.mode == .running else { return false }
      case .cycling:
        guard data.trip.mode == .cycling else { return false }
      case .automotive:
        guard data.trip.mode == .automotive else { return false }
      }
    default: return false
    }
    return true
  }

  private func matchHandlers() {
    let now = Date()

    // Check each handler for a current or delayed match
    for (id, handler) in handlers {
      var updated = handler

      if match(context: handler.context) {
        // Update handler date matched
        updated = updated.update(matched: now)

        // Handle timing
        switch handler.timing {
        case .upon:

          // Check if we've already notified
          if !handler.notified {
            // All clear, notify
            notify(handler: updated)
            updated = updated.update(notified: true)
          }

        case let .after(delay):

          // Check if this is the first match
          if let notifyAfter = handler.notifyAfter {
            // If we haven't already notified and enough time has passed, notify
            if !handler.notified && now.timeIntervalSince(notifyAfter) > 0 {
              notify(handler: updated)
              updated = updated.update(notified: true)
            }
          } else {
            // Set notify after
            updated = updated.update(notifyAfter: now.addingTimeInterval(delay.rawValue))
          }
        }
      } else {

        // Not / no longer a match, reset notified status
        updated = updated.update(notified: false).update(notifyAfter: nil)
      }

      // Send change update
      var update = SketchUpdate<ContextHandler>()
      update.changed.insert(updated)
      latestHandlerUpdate.value = update

      handlers[id] = updated
    }
  }

  private func notify(handler: ContextHandler) {
    guard
      let callback = registry[handler.id],
      !handler.notified else { return }
    callback()
  }
}
