import Foundation
import RxSwift
import CoreLocation

internal final class ContextManager {

  private var registry: [String : (Context, () -> Void)] = [:]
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

  /// Registers a Context describing conditions when met, will notify the caller
  /// by calling callback. Registering a Context with an id that has already
  /// been registered will replace the previously registered Context and callback.
  ///
  /// - Parameters:
  ///   - context: A configured Context
  ///   - callback: Closure that will be called when the Context is matched
  func register(context: Context, with callback: @escaping () -> Void) {
    registry[context.id] = (context, callback)

    // Handle context data
    if contextData[context.id] == nil {
      let data = ContextData(id: context.id)
      contextData[context.id] = data

      // Send an update
      var update = SketchUpdate<ContextData>()
      update.added.insert(data)
      latestContextDataUpdate.value = update
    }
  }

  /// Unregisters a Context. After unregistering, the associated callback will
  /// no longer be called.
  ///
  /// - Parameter context: A previously registered Context
  func unregister(context: Context) {
    registry.removeValue(forKey: context.id)

    // Handle context data
    guard let data = contextData[context.id] else { return }
    contextData.removeValue(forKey: context.id)

    // Send an update
    var update = SketchUpdate<ContextData>()
    update.removed.insert(data)
    latestContextDataUpdate.value = update
  }

  /// Unregisters a Context. After unregistering, the associated callback will
  /// no longer be called.
  ///
  /// - Parameter id: An id corresponding to the Context to be unregistered
  func unregisterContext(withId id: String) {
    registry.removeValue(forKey: id)

    // Handle context data
    guard let data = contextData[id] else { return }
    contextData.removeValue(forKey: id)

    // Send an update
    var update = SketchUpdate<ContextData>()
    update.removed.insert(data)
    latestContextDataUpdate.value = update
  }

  /// Unregisters all registered Contexts and their associatecd callbacks
  func unregisterAllContexts() {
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

  func processState(_ state: [String : SetFeature]) {

    var prototypeContexts = [Context]()

    // Enter place
    if let arrival = state[FeatureType.arrival.rawValue], arrival.changed ?? true {
      // upon enter place(any) -- every arrival
      // upon enter place(home) -- only if arrival to home
      // upon enter place(location) -- every arrival
      prototypeContexts.append(contentsOf: placeContextsFor(timing: .upon, action: .enter, withPlaceId: arrival.association))
    }

    // Exit place
    if let departure = state[FeatureType.departure.rawValue], departure.changed ?? true {
      // upon exit place(any) -- every departure
      // upon exit place(home) -- only if departing from home
      // upon exit place(location) -- every departure
      prototypeContexts.append(contentsOf: placeContextsFor(timing: .upon, action: .exit, withPlaceId: departure.association))
    }

    // Enter / exit wifi
    if let wifi = state[FeatureType.wifiState.rawValue], wifi.changed ?? true {
      if wifi.intVector[0] == 1 {
        prototypeContexts.append(Context(id: "prototype", notificationTiming: .upon, eventAction: .enter, eventState: .wifi))
      }
      if wifi.intVector[0] == 0 {
        prototypeContexts.append(Context(id: "prototype", notificationTiming: .upon, eventAction: .exit, eventState: .wifi))
      }
    }

    // Enter / exit wwan
    if let wwan = state[FeatureType.wwanState.rawValue], wwan.changed ?? true {
      if wwan.intVector[0] == 1 {
        prototypeContexts.append(Context(id: "prototype", notificationTiming: .upon, eventAction: .enter, eventState: .wwan))
      }
      if wwan.intVector[0] == 0 {
        prototypeContexts.append(Context(id: "prototype", notificationTiming: .upon, eventAction: .exit, eventState: .wwan))
      }
    }

    // Enter / exit connectivity
    if let connectivity = state[FeatureType.connectivityState.rawValue], connectivity.changed ?? true {
      if connectivity.intVector[0] == 1 {
        prototypeContexts.append(Context(id: "prototype", notificationTiming: .upon, eventAction: .enter, eventState: .connectivity))
        prototypeContexts.append(Context(id: "prototype", notificationTiming: .upon, eventAction: .exit, eventState: .noConnectivity))
      }
      if connectivity.intVector[0] == 0 {
        prototypeContexts.append(Context(id: "prototype", notificationTiming: .upon, eventAction: .exit, eventState: .connectivity))
        prototypeContexts.append(Context(id: "prototype", notificationTiming: .upon, eventAction: .enter, eventState: .noConnectivity))
      }
    }

    // Enter / exit plugged in
    if let pluggedIn = state[FeatureType.pluggedInState.rawValue], pluggedIn.changed ?? true {
      if pluggedIn.intVector[0] == 1 {
        prototypeContexts.append(Context(id: "prototype", notificationTiming: .upon, eventAction: .enter, eventState: .pluggedIn))
        prototypeContexts.append(Context(id: "prototype", notificationTiming: .upon, eventAction: .exit, eventState: .notPluggedIn))
      }
      if pluggedIn.intVector[0] == 0 {
        prototypeContexts.append(Context(id: "prototype", notificationTiming: .upon, eventAction: .exit, eventState: .pluggedIn))
        prototypeContexts.append(Context(id: "prototype", notificationTiming: .upon, eventAction: .enter, eventState: .notPluggedIn))
      }
    }

    // Enter / exit moving
    if let moving = state[FeatureType.movingState.rawValue], moving.changed ?? true {
      if moving.intVector[0] == 1 {
        prototypeContexts.append(Context(id: "prototype", notificationTiming: .upon, eventAction: .enter, eventState: .moving))
        prototypeContexts.append(Context(id: "prototype", notificationTiming: .upon, eventAction: .exit, eventState: .notMoving))
      }
      if moving.intVector[0] == 0 {
        prototypeContexts.append(Context(id: "prototype", notificationTiming: .upon, eventAction: .exit, eventState: .moving))
        prototypeContexts.append(Context(id: "prototype", notificationTiming: .upon, eventAction: .enter, eventState: .notMoving))
      }
    }

    // Enter / exit activity
    if let activity = state[FeatureType.activityState.rawValue], activity.changed ?? true {
      if activity.intVector[1] == 1 {
        prototypeContexts.append(Context(id: "prototype", notificationTiming: .upon, eventAction: .enter, eventState: .walking))
      }
      if activity.intVector[2] == 1 {
        prototypeContexts.append(Context(id: "prototype", notificationTiming: .upon, eventAction: .enter, eventState: .running))
      }
      if activity.intVector[3] == 1 {
        prototypeContexts.append(Context(id: "prototype", notificationTiming: .upon, eventAction: .enter, eventState: .automotive))
      }
      if activity.intVector[4] == 1 {
        prototypeContexts.append(Context(id: "prototype", notificationTiming: .upon, eventAction: .enter, eventState: .cycling))
      }
    }

    matchAndNotify(prototypes: prototypeContexts)
  }

  private func placeContextsFor(timing: NotificationTiming, action: EventAction, withPlaceId placeId: String?) -> [Context] {

    func context(forTiming timing: NotificationTiming, andAction action: EventAction, andPlaceType type: PlaceType) -> Context {
      return Context(id: "prototype", notificationTiming: timing, eventAction: action, eventState: .place(type: type))
    }

    var prototypeContexts = [Context]()
    if let placeId = placeId,
       let place = SetSDK.instance.placesSketch.find(byId: placeId) {

      let location = CLLocation(latitude: place.median[1], longitude: place.median[0])

      prototypeContexts.append(context(forTiming: timing, andAction: action, andPlaceType: .any))
      prototypeContexts.append(context(forTiming: timing, andAction: action, andPlaceType: .location(location: location)))

      if place.label == "home" {
        prototypeContexts.append(context(forTiming: timing, andAction: action, andPlaceType: .home))
      }
    }

    return prototypeContexts
  }

  private func matchAndNotify(prototypes: [Context]) {
    let now = Date()
    var matching: [(Context, () -> Void)] = []

    // Check each registered context for a current or delayed match
    for (id, registration) in registry {
      guard let data = contextData[id] else { continue }
      let context = registration.0
      let isMatch = prototypes.contains(context)
      switch context.notificationTiming {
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
