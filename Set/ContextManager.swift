import Foundation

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
    print(state[FeatureType.stateChange.rawValue] ?? "none")
  }
}
