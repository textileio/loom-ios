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

    if let arrival = state[FeatureType.arrival.rawValue] {
      // upon enter place(any) -- every arrival
      // upon enter place(home) -- only if arrival to home
      // upon enter place(location) -- every arrival
      prototypeContexts.append(contentsOf: contextsFor(timing: .upon, action: .enter, feature: arrival))

      // after(delay) enter place(any)
      // after(delay) enter place(home)
      // after(delay) enter place(location)
      clearTimers(featureType: .departure)
      createTimers(featureType: .arrival, action: .enter, feature: arrival)
    }

    if let departure = state[FeatureType.departure.rawValue] {
      // upon exit place(any) -- every departure
      // upon exit place(home) -- only if departing from home
      // upon exit place(location) -- every departure
      prototypeContexts.append(contentsOf: contextsFor(timing: .upon, action: .exit, feature: departure))

      // after(delay) exit place(any)
      // after(delay) exit place(home)
      // after(delay) exit place(location)
      clearTimers(featureType: .arrival)
      createTimers(featureType: .departure, action: .exit, feature: departure)
    }

    // before(leadtime) enter place -- Can we support this yet????

    // before(leadtime) exit place(any) -- every departure
    // before(leadtime) exit place(home) -- only if departing from home
    // before(leadtime) exit place(location) -- every departure

    if let reachability = state[FeatureType.reachabilityState.rawValue] {
      // upon enter wifi -- only on change to wifi from wwan / no service
      prototypeContexts.append(contentsOf: contextsFor(timing: .upon, action: .enter, feature: reachability))

      // after(delay) enter wifi
      clearTimers(featureType: .reachabilityState)
      createTimers(featureType: .reachabilityState, action: .enter, feature: reachability)
    }

    matchAndNotify(prototypes: prototypeContexts)
  }

  private func contextsFor(timing: NotificationTiming, action: EventAction, state: EventState, feature: SetFeature) -> [Context] {

    func context(forTiming timing: NotificationTiming, andAction action: EventAction, andPlaceType type: PlaceType) -> Context {
      return Context(id: "prototype", notificationTiming: timing, eventAction: action, eventState: .place(type: type))
    }

    var prototypeContexts = [Context]()
    switch state {
    case .place:
      if let placeId = feature.association,
         let place = SetSDK.instance.placesSketch.find(byId: placeId) {

        let location = CLLocation(latitude: place.median[1], longitude: place.median[0])

        prototypeContexts.append(context(forTiming: timing, andAction: action, andPlaceType: .any))
        prototypeContexts.append(context(forTiming: timing, andAction: action, andPlaceType: .location(location: location)))

        if place.label == "home" {
          prototypeContexts.append(context(forTiming: timing, andAction: action, andPlaceType: .home))
        }
      }
    case .wifi:

    }

    return prototypeContexts
  }

  private func clearTimers(featureType: FeatureType) {
    timers[featureType]?.forEach { $0.invalidate() }
    timers[featureType]?.removeAll()
  }

  private func createTimers(featureType: FeatureType, action: EventAction, feature: SetFeature) {
    clearTimers(featureType: featureType)
    timers[featureType] = NotificationTimingDuration.all.map { duration in
      return Timer.scheduledTimer(withTimeInterval: duration.rawValue, repeats: false) { [unowned self] _ in
        let prototypeContexts = self.contextsFor(timing: .after(delay: duration), action: action, feature: feature)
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
