import Foundation

public extension SetSDK {
  /// Registeres a Context describing conditions when met, will notify the caller
  /// by calling callback. Registering a Context with an id that has already
  /// been regiesterd will replace the previously registered Context and callback.
  ///
  /// - Parameters:
  ///   - context: A configured Context
  ///   - callback: Closure that will be called when the Context is matched
  public func register(context: Context, withCallback callback: @escaping () -> Void) {
    contextManager.register(context: context, withCallback: callback)
  }

  /// Unregisters a Context. After unregistering, the associated callback will
  /// no longer be called.
  ///
  /// - Parameter context: A previously registered Context
  public func unregister(context: Context) {
    contextManager.unregister(context: context)
  }

  /// Unregisters a Context. After unregistering, the associated callback will
  /// no longer be called.
  ///
  /// - Parameter id: An id corresponding to the Context to be unregistered
  public func unregisterContext(withId id: String) {
    contextManager.unregisterContext(withId: id)
  }

  /// Unregisters all registered Contexts and their associatecd callbacks
  public func unregisterAllContexts() {
    contextManager.unregisterAllContexts()
  }
}
