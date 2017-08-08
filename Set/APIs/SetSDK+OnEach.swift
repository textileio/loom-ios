import Foundation

public extension SetSDK {
  /// Registers a context event handler that will be called when any of the supplied
  /// contexts are matched. Registering with an id that has already been
  /// registered will replace the previous registration and event handler.
  ///
  /// - Parameters:
  ///   - context: A list of Contexts, any of which may be matched
  ///   - delay: Delay the delivery of the start ContextEvent
  ///   - id: A string identifier (will be auto-assigned if absent)
  ///   - callback: Closure that will be called with each ContextEvent
  public static func onEach(_ contexts: Context..., delay: EventDelay? = nil,
                            withGroupId id: String = UUID().uuidString,
                            eventHandler: @escaping (ContextEvent) -> Void) {
    let timing: EventTiming
    if let delay = delay {
      timing = .after(delay: delay)
    } else {
      timing = .upon
    }
    for (i, context) in contexts.enumerated() {
      let handler = ContextHandler(id: id + "_\(i)", context: [context], timing: timing)
      SetSDK.instance.contextManager.registerHandler(handler: handler, with: eventHandler)
    }
  }

  /// Unregisters all context event handlers corresponding to a group identifier.
  /// After unregistering, the event handlers will no longer be called.
  ///
  /// - Parameter id: An id corresponding to the event handler to be unregistered
  public static func remove(byGroupId id: String) {
    for (name, _) in SetSDK.instance.contextManager.handlers {
      if name.hasPrefix(id) {
       SetSDK.instance.contextManager.unregisterHandler(withId: name)
      }
    }
  }

}
