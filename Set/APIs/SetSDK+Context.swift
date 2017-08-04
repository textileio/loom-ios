import Foundation

public extension SetSDK {
  /// Registers a context event handler that will be called when one or more provided
  /// contexts are matched. Registering with an id that has already been
  /// registered will replace the previous registration and event handler.
  ///
  /// - Parameters:
  ///   - context: A list of Context to match
  ///   - delay: Delay the delivery of the start ContextEvent
  ///   - id: A string identifier (will be auto-assigned if absent)
  ///   - callback: Closure that will be called with ContextEvent(s)
  public static func on(_ context: Context..., delay: EventDelay? = nil, withId id: String = UUID().uuidString, eventHandler: @escaping (ContextEvent) -> Void) {
    let timing: EventTiming
    if let delay = delay {
      timing = .after(delay: delay)
    } else {
      timing = .upon
    }
    let handler = ContextHandler(id: id, context: context, timing: timing)
    SetSDK.instance.contextManager.registerHandler(handler: handler, with: eventHandler)
  }

  /// Unregisters a context event handler corresponding to an identifier.
  /// After unregistering, the event handler will no longer be called.
  ///
  /// - Parameter id: An id corresponding to the event handler to be unregistered
  public static func remove(byId id: String) {
    SetSDK.instance.contextManager.unregisterHandler(withId: id)
  }

  /// Unregisters all registered context event handlers.
  public static func removeAll() {
    SetSDK.instance.contextManager.unregisterAllHandlers()
  }

  /// Returns a Bool indicating whether or not the provides contexts are currenty matched.
  ///
  /// - Parameter context: Context list to match against
  public static func match(context: Context...) -> Bool {
    return SetSDK.instance.contextManager.match(context: context)
  }

  /// Returns the latest context collection.
  ///
  /// - Returns: An optional ContextStateCollection
  public static func getLatest() -> ContextStateCollection? {
    return SetSDK.instance.contextManager.latestStateCollection.value
  }

}
