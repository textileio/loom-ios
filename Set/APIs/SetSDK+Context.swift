import Foundation

public extension SetSDK {
  /// Registers a context event handler that will be called when one or more provided
  /// contexts are matched. Registering with an id that has already been
  /// registered will replace the previous registration and event handler.
  ///
  /// - Parameters:
  ///   - id: A string identifier
  ///   - context: Context list
  ///   - callback: Closure that will be called when context is matched
  public static func on(_ id: String, context: Context..., timing: NotificationTiming = .upon, eventHandler: @escaping () -> Void) {
    let handler = ContextHandler(id: id, context: context, timing: timing)
    SetSDK.instance.contextManager.registerHandler(withId: id, handler: handler, with: eventHandler)
  }

  /// Unregisters a context event handler corresponding to an identifier.
  /// After unregistering, the event handler will no longer be called.
  ///
  /// - Parameter id: An id corresponding to the event handler to be unregistered
  public static func remove(_ id: String) {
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

}
