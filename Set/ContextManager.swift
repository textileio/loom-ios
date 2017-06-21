import Foundation
import CoreLocation

class ContextManager {

  private var registry: [String : (Context, () -> Void)] = [:]

  /// Registeres a Context describing conditions when met, will notify the caller
  /// by calling callback. Registering a Context with an id that has already
  /// been regiesterd will replace the previously registered Context and callback.
  ///
  /// - Parameters:
  ///   - context: A configured Context
  ///   - callback: Closure that will be called when the Context is matched
  func register(context: Context, withCallback callback: @escaping () -> Void) {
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
//    print(state[FeatureType.departure.rawValue] ?? "none")

    var prototypeContexts = [Context]()

    // upon enter place(any) -- every arrival
    // upon enter place(home) -- only if arrival to home
    // upon enter place(location) -- every arrival
    // upon exit place(any) -- every departure
    // upon exit place(home) -- only if departing from home
    // upon exit place(location) -- every departure
    func uponContexts(forFeatureType featureType: FeatureType) -> [Context] {

      func uponContext(forAction action: EventAction, andPlaceType type: SetPlaceType) -> Context {
        return Context(id: "prototype", eventTiming: .upon, eventAction: action, eventState: .place(type: type))
      }

      guard featureType == .arrival || featureType == .departure else { return [] }
      let action: EventAction = featureType == .arrival ? .enter : .exit

      var prototypeContexts = [Context]()
      if let feature = state[featureType.rawValue],
        let placeId = feature.association,
        let place = SetSDK.instance.placesSketch.find(byId: placeId) {

        let location = CLLocation(latitude: place.median[1], longitude: place.median[0])

        prototypeContexts.append(uponContext(forAction: action, andPlaceType: .any))
        prototypeContexts.append(uponContext(forAction: action, andPlaceType: .location(location: location)))

        if place.label == "home" {
          prototypeContexts.append(uponContext(forAction: action, andPlaceType: .home))
        }
      }
      return prototypeContexts
    }

    [.arrival, .departure].forEach { prototypeContexts.append(contentsOf: uponContexts(forFeatureType: $0)) }

    // after(delay) enter place(any)
    // after(delay) enter place(home)
    // after(delay) enter place(location)

    // before(leadtime) enter place -- Can we support this yet????

    // after(delay) exit place(any)
    // after(delay) exit place(home)
    // after(delay) exit place(location)

    // before(leadtime) exit place(any) -- every departure
    // before(leadtime) exit place(home) -- only if departing from home
    // before(leadtime) exit place(location) -- every departure

    let matching: [(Context, () -> Void)] = registry.values.filter { context, _ in
      prototypeContexts.contains(context)
    }

    matching.forEach { $0.1() }

  }
}
