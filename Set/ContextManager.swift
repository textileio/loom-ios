import Foundation
import CoreLocation

class ContextManager {

  private var registry: [String : (Context, () -> Void)] = [:]
  private var timers: [FeatureType : [Timer]] = [:]

  /// Registeres a Context describing conditions when met, will notify the caller
  /// by calling callback. Registering a Context with an id that has already
  /// been regiesterd will replace the previously registered Context and callback.
  ///
  /// - Parameters:
  ///   - context: A configured Context
  ///   - callback: Closure that will be called when the Context is matched
  func register(context: Context, with callback: @escaping () -> Void) {
    registry[context.id] = (context, callback)
  }

  /// Unregisters a Context. After unregistering, the associated callback will
  /// no longer be called.
  ///
  /// - Parameter context: A previously registered Context
  func unregister(context: Context) {
    registry.removeValue(forKey: context.id)
  }

  /// Unregisters a Context. After unregistering, the associated callback will
  /// no longer be called.
  ///
  /// - Parameter id: An id corresponding to the Context to be unregistered
  func unregisterContext(withId id: String) {
    registry.removeValue(forKey: id)
  }

  /// Unregisters all registered Contexts and their associatecd callbacks
  func unregisterAllContexts() {
    registry.removeAll()
  }

  func processState(_ state: [String : SetFeature]) {

    var prototypeContexts = [Context]()

    if let arrival = state[FeatureType.arrival.rawValue], arrival.changed ?? true {
      // upon enter place(any) -- every arrival
      // upon enter place(home) -- only if arrival to home
      // upon enter place(location) -- every arrival
      prototypeContexts.append(contentsOf: placeContextsFor(timing: .upon, action: .enter, withPlaceId: arrival.association))

      // after(delay) enter place(any)
      // after(delay) enter place(home)
      // after(delay) enter place(location)
      clearTimers(featureType: .departure)
      createTimers(featureType: .arrival, action: .enter, withPlaceId: arrival.association)
    }

    if let departure = state[FeatureType.departure.rawValue], departure.changed ?? true {
      // upon exit place(any) -- every departure
      // upon exit place(home) -- only if departing from home
      // upon exit place(location) -- every departure
      prototypeContexts.append(contentsOf: placeContextsFor(timing: .upon, action: .exit, withPlaceId: departure.association))

      // after(delay) exit place(any)
      // after(delay) exit place(home)
      // after(delay) exit place(location)
      clearTimers(featureType: .arrival)
      createTimers(featureType: .departure, action: .exit, withPlaceId: departure.association)
    }

    // before(leadtime) enter place -- Can we support this yet????

    // before(leadtime) exit place(any) -- every departure
    // before(leadtime) exit place(home) -- only if departing from home
    // before(leadtime) exit place(location) -- every departure

    if let wifi = state[FeatureType.wifiState.rawValue], wifi.changed ?? true {
      // upon enter wifi -- change to wifi from no wifi
      if wifi.intVector[0] == 1 {
        prototypeContexts.append(Context(id: "prototype", notificationTiming: .upon, eventAction: .enter, eventState: .wifi))

        // after(delay) enter wifi
        clearTimers(featureType: .wifiState)
        createTimers(featureType: .wifiState, action: .enter, withEventState: .wifi)
      }
      if wifi.intVector[0] == 0 {
        prototypeContexts.append(Context(id: "prototype", notificationTiming: .upon, eventAction: .exit, eventState: .wifi))

        // after(delay) exit wifi
        clearTimers(featureType: .wifiState)
        createTimers(featureType: .wifiState, action: .exit, withEventState: .wifi)
      }
    }

    if let wwan = state[FeatureType.wwanState.rawValue], wwan.changed ?? true {
      // upon enter wwan -- change to wwan from no wwan
      if wwan.intVector[0] == 1 {
        prototypeContexts.append(Context(id: "prototype", notificationTiming: .upon, eventAction: .enter, eventState: .wwan))

        // after(delay) enter wwan
        clearTimers(featureType: .wwanState)
        createTimers(featureType: .wwanState, action: .enter, withEventState: .wwan)
      }
      if wwan.intVector[0] == 0 {
        prototypeContexts.append(Context(id: "prototype", notificationTiming: .upon, eventAction: .exit, eventState: .wwan))

        // after(delay) exit wwan
        clearTimers(featureType: .wwanState)
        createTimers(featureType: .wwanState, action: .exit, withEventState: .wwan)
      }
    }

    if let connectivity = state[FeatureType.connectivityState.rawValue], connectivity.changed ?? true {
      // upon enter connectivity -- change to connectivity from no connectivity
      if connectivity.intVector[0] == 1 {
        prototypeContexts.append(Context(id: "prototype", notificationTiming: .upon, eventAction: .enter, eventState: .connectivity))

        // after(delay) enter wwan
        clearTimers(featureType: .connectivityState)
        createTimers(featureType: .connectivityState, action: .enter, withEventState: .connectivity)
      }
      if connectivity.intVector[0] == 0 {
        prototypeContexts.append(Context(id: "prototype", notificationTiming: .upon, eventAction: .exit, eventState: .connectivity))

        // after(delay) exit connectivity
        clearTimers(featureType: .connectivityState)
        createTimers(featureType: .connectivityState, action: .exit, withEventState: .connectivity)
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

  private func clearTimers(featureType: FeatureType) {
    timers[featureType]?.forEach { $0.invalidate() }
    timers[featureType]?.removeAll()
  }

  private func createTimers(featureType: FeatureType, action: EventAction, withEventState eventState: EventState) {
    clearTimers(featureType: featureType)
    timers[featureType] = NotificationTimingDuration.all.map { duration in
      return Timer.scheduledTimer(withTimeInterval: duration.rawValue, repeats: false) { [unowned self] _ in
        let prototypeContext = Context(id: "prototype", notificationTiming: .after(delay: duration), eventAction: action, eventState: eventState)
        self.matchAndNotify(prototypes: [prototypeContext])
      }
    }
  }

  private func createTimers(featureType: FeatureType, action: EventAction, withPlaceId placeId: String?) {
    clearTimers(featureType: featureType)
    timers[featureType] = NotificationTimingDuration.all.map { duration in
      return Timer.scheduledTimer(withTimeInterval: duration.rawValue, repeats: false) { [unowned self] _ in
        let prototypeContexts = self.placeContextsFor(timing: .after(delay: duration), action: action, withPlaceId: placeId)
        self.matchAndNotify(prototypes: prototypeContexts)
      }
    }
  }

  private func matchAndNotify(prototypes: [Context]) {
    let matching: [(Context, () -> Void)] = registry.values.filter { context, _ in
      prototypes.contains(context)
    }
    matching.forEach { $0.1() }
  }
}
