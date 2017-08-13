import Foundation

public extension SetSDK {

  /// Registers a context event handler that will be called when one or more provided
  /// contexts are matched. Registering with an id that has already been
  /// registered will replace the previous registration and event handler.
  ///
  /// - Parameters:
  ///   - context: A list of Context to match
  ///   - eventConstraints: A list of custom event constraints that must all be satisfied alongside the provided context
  ///   - delay: Delay the delivery of the start ContextEvent
  ///   - id: A string identifier (will be auto-assigned if absent)
  ///   - callback: Closure that will be called with ContextEvent(s)
  public static func on(_ context: Context...,
                        eventConstraints: [EventConstraint] = [],
                        delay: EventDelay? = nil,
                        withId id: String = UUID().uuidString,
                        eventHandler: @escaping (ContextEvent) -> Void) {
    let timing: EventTiming
    if let delay = delay {
      timing = .after(delay: delay)
    } else {
      timing = .upon
    }
    let handler = ContextHandler(id: id, context: context, timing: timing, type: .all, eventConstraints: eventConstraints)
    SetSDK.instance.contextManager.registerHandler(handler: handler, with: eventHandler)
  }

//  internal static func addOn(_ context: Context...,
//                        eventConstraints: [EventConstraint] = [],
//                        delay: EventDelay? = nil,
//                        withId id: String = UUID().uuidString) {
//    let timing: EventTiming
//    if let delay = delay {
//      timing = .after(delay: delay)
//    } else {
//      timing = .upon
//    }
//    let handler = ContextHandler(id: id, context: context, timing: timing, type: .all, eventConstraints: eventConstraints)
//    SetSDK.instance.contextManager.registerHandler(handler: handler, with: eventHandler)
//  }

  /// Registers a context event handler that will be called when any of the supplied
  /// contexts are matched. Registering with an id that has already been
  /// registered will replace the previous registration and event handler.
  ///
  /// - Parameters:
  ///   - context: A list of Contexts, any of which may be matched
  ///   - eventConstraints: A list of custom event constraints that must all be satisfied alongside the provided context
  ///   - delay: Delay the delivery of the start ContextEvent
  ///   - id: A string identifier (will be auto-assigned if absent)
  ///   - callback: Closure that will be called with each ContextEvent
  public static func onAny(_ context: Context...,
                           eventConstraints: [EventConstraint] = [],
                           delay: EventDelay? = nil,
                           withId id: String = UUID().uuidString,
                           eventHandler: @escaping (ContextEvent) -> Void) {
    let timing: EventTiming
    if let delay = delay {
      timing = .after(delay: delay)
    } else {
      timing = .upon
    }
    let handler = ContextHandler(id: id, context: context, timing: timing, type: .any, eventConstraints: eventConstraints)
    SetSDK.instance.contextManager.registerHandler(handler: handler, with: eventHandler)
  }

  /// Un-registers a context event handler corresponding to an identifier.
  /// After un-registering, the event handler will no longer be called.
  ///
  /// - Parameter id: An id corresponding to the event handler to be un-registered
  public static func remove(byId id: String) {
    SetSDK.instance.contextManager.unregisterHandler(withId: id)
  }

  /// Un-registers all registered context event handlers.
  public static func removeAll() {
    SetSDK.instance.contextManager.unregisterAllLocalHandlers()
  }

  /// Returns a Bool indicating whether or not _any_ of the provided contexts are matched.
  ///
  /// - Parameter: context Context list to match against
  public static func matchAny(context: Context...) -> Bool {
    return SetSDK.instance.contextManager.matchAny(context: context)
  }

  /// Returns a Bool indicating whether or not _all_ of the provided contexts are matched.
  ///
  /// - Parameter: context Context list to match against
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
