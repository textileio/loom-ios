import Foundation
import RxSwift
import CoreLocation

internal struct ContextHandler {
  let id: String
  let context: [Context]
  let timing: NotificationTiming
}

internal final class ContextManager {

  private(set) var state: [String : State] = [:]
  lazy private(set) var stateCollection: Observable<StateCollection> = self.latestStateCollection
    .asObservable()
    .filter { $0 != nil }
    .map { $0! }
    .share()
  let latestStateCollection: Variable<StateCollection?> = Variable(nil)

  private var registry: [String : (ContextHandler, () -> Void)] = [:]

  private(set) var contextData: [String : ContextData] = [:]
  lazy private(set) var contextDataUpdates: Observable<SketchUpdate<ContextData>> = self.latestContextDataUpdate
    .asObservable()
    .filter { $0 != nil }
    .map { $0! }
    .share()
  private let latestContextDataUpdate: Variable<SketchUpdate<ContextData>?> = Variable(nil)

  init(contextData: [ContextData]) {
    for data in contextData {
      self.contextData[data.id] = data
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
    registry[id] = (handler, callback)

    // Handle context data
    if contextData[id] == nil {
      let data = ContextData(id: id)
      contextData[id] = data

      // Send an update
      var update = SketchUpdate<ContextData>()
      update.added.insert(data)
      latestContextDataUpdate.value = update
    }
  }

  /// Unregisters a ContextHandler. After unregistering, the associated callback will
  /// no longer be called.
  ///
  /// - Parameter id: An id corresponding to the ContextHandler to be unregistered
  func unregisterHandler(withId id: String) {
    registry.removeValue(forKey: id)

    // Handle context data
    guard let data = contextData[id] else { return }
    contextData.removeValue(forKey: id)

    // Send an update
    var update = SketchUpdate<ContextData>()
    update.removed.insert(data)
    latestContextDataUpdate.value = update
  }

  /// Unregisters all registered ContextHandlers and their associatecd callbacks
  func unregisterAllHandlers() {
    registry.removeAll()

    // Handle context data
    for (_, data) in contextData {
      // Send an update
      var update = SketchUpdate<ContextData>()
      update.removed.insert(data)
      latestContextDataUpdate.value = update
    }
    contextData.removeAll()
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
    let now = Date()

    // Handle place states
    if let arrival = SetSDK.instance.checkOutIn.arrival.value,
       let arriveId = arrival.id,
       let place = SetSDK.instance.placesSketch.find(byId: arriveId) {
      var start: Date = Date()
      if state["arrival"]?.id == place.id {
        start = state["arrival"]?.bounds.rawBounds.start ?? Date()
      }
      let place = Place(id: place.id,
                        location: CLLocationCoordinate2D(latitude: place.median[1],
                                                         longitude: place.median[0]),
                        label: place.label)
      state["arrival"] = .place(data: (place: place, bounds: .current(start: start, end: nil), confidence: 1))
    } else {
      state.removeValue(forKey: "arrival")
    }

    if let departure = SetSDK.instance.checkOutIn.departure.value,
       let departureId = departure.id,
       let place = SetSDK.instance.placesSketch.find(byId: departureId) {
      var start: Date = now
      if state["departure"]?.id == place.id {
        start = state["departure"]?.bounds.rawBounds.start ?? now
      }
      let place = Place(id: place.id,
                        location: CLLocationCoordinate2D(latitude: place.median[1],
                                                         longitude: place.median[0]),
                        label: place.label)
      state["departure"] = .place(data: (place: place, bounds: .current(start: start, end: nil), confidence: 1))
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
    var matching: [(ContextHandler, () -> Void)] = []

    // Check each registered context for a current or delayed match
    for (id, registration) in registry {
      guard let data = contextData[id] else { continue }
      let handler = registration.0
      let isMatch = match(context: handler.context)
      switch handler.timing {
      case .upon:
        if isMatch {
          matching.append(registration)
        }
      case let .after(delay):
        if isMatch {
          // First time match or got another match before delay expired. Reset.
          let updatedData = data.update(validAfter: now.addingTimeInterval(delay.rawValue))
          contextData[id] = updatedData

          // Send an update
          var update = SketchUpdate<ContextData>()
          update.changed.insert(updatedData)
          latestContextDataUpdate.value = update

          continue
        }

        // If an old match, check to see if enough time has passed
        if let validAfter = data.validAfter, now.timeIntervalSince(validAfter) >= 0 {
          // Reset after date
          let updatedData = data.update(validAfter: nil)
          contextData[id] = updatedData

          // Send an update
          var update = SketchUpdate<ContextData>()
          update.changed.insert(updatedData)
          latestContextDataUpdate.value = update

          matching.append(registration)
        }
      }
    }

    // For each match, update it's match count and call it's handler
    for match in matching {
      guard let data = contextData[match.0.id] else { continue }
      let updatedData = data.incrementMatchCount()
      contextData[match.0.id] = updatedData

      // Send an update
      var update = SketchUpdate<ContextData>()
      update.changed.insert(updatedData)
      latestContextDataUpdate.value = update

      // TODO: send a matched event to remote?

      match.1()
    }
  }
}
