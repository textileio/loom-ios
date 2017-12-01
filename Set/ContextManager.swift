import Foundation
import CoreLocation

internal final class ContextManager: Updatable {

  private let instance: SetSDK
  let state: ContextStateState

  private var registry: [String : ((ContextEvent) -> Void)] = [:]

  // TODO: We should just persist this data structure, not the array of
  // ContextHandles that back it, only to be synced with this data structure
  private(set) var handlers: [String : ContextHandler] = [:]

  init(instance: SetSDK = SetSDK.instance) {
    self.instance = instance
    let collection: ContextStateCollection? = instance.storage?.retrieveObject(forKey: Storage.Keys.contextStateCollection)
    let handlers: [ContextHandler] = instance.storage?.retrieveObject(forKey: Storage.Keys.contextHandlers) ?? []
    self.state = ContextStateState(instance: instance)
    if let collection = collection {
      self.state.set(collection: collection)
    }
    for handler in handlers {
      self.handlers[handler.id] = handler
    }
  }

  /// Registers a ContextHandler describing conditions when met, will notify the caller
  /// by calling callback. Registering a ContextHandler with an id that has already
  /// been registered will replace the previously registered ContextHandler and callback.
  ///
  /// - Parameters:
  ///   - handler: A ContextHandler
  ///   - callback: Closure that will be called with ContextEvent(s)
  func registerHandler(handler: ContextHandler, with callback: @escaping (ContextEvent) -> Void) {
    registry[handler.id] = callback

    // Add the handler if it hasn't already been added from init
    // (This allows us to maintain history for this context via realm)
    if handlers[handler.id] == nil {
      handlers[handler.id] = handler

      // Persist the new handler
      var existingHandlers: [ContextHandler] = instance.storage?.retrieveObject(forKey: Storage.Keys.contextHandlers) ?? []
      existingHandlers.append(handler)
      try? instance.storage?.store(object: existingHandlers, withKey: Storage.Keys.contextHandlers)
    }
  }

  /// Registers remote ContextHandlers describing conditions when met, will notify the caller
  /// by calling callback. Registering a ContextHandler with an id that has already
  /// been registered will replace the previously registered ContextHandler if it's updated field
  /// is greater than the existing one.
  ///
  /// - Parameters:
  ///   - handlers: ContextHandlers
  func registerRemoteHandlers(handlers: [ContextHandler]) {
    var update = SketchUpdate<ContextHandler>()

    // Handle deletions
    let newHandlerIds = handlers.map { $0.id }
    
    for (id, handler) in self.handlers where !newHandlerIds.contains(id) && handler.remote {
      self.handlers.removeValue(forKey: id)
      update.removed.insert(handler)
    }

    // Handle changes and additions
    for handler in handlers where handler.remote {
      if let existing = self.handlers[handler.id] {
        guard handler.updated > existing.updated else { continue }
        self.handlers[handler.id] = handler
        update.removed.insert(existing)
        update.added.insert(handler)
      } else {
        self.handlers[handler.id] = handler
        update.added.insert(handler)
      }
    }

    // Write update
    var existingHandlers: [ContextHandler] = instance.storage?.retrieveObject(forKey: Storage.Keys.contextHandlers) ?? []
    for removed in update.removed {
      if let indexToRemove = existingHandlers.index(of: removed) {
        existingHandlers.remove(at: indexToRemove)
      }
    }
    existingHandlers.append(contentsOf: update.added)
    try? instance.storage?.store(object: existingHandlers, withKey: Storage.Keys.contextHandlers)
  }

  /// Un-registers a ContextHandler. After un-registering, the associated callback will
  /// no longer be called.
  ///
  /// - Parameter id: An id corresponding to the ContextHandler to be unregistered
  func unregisterHandler(withId id: String) {
    registry.removeValue(forKey: id)

    guard let handler = handlers[id] else { return }

    // Remove the handler
    handlers.removeValue(forKey: id)

    // Write removal update
    var existingHandlers: [ContextHandler] = instance.storage?.retrieveObject(forKey: Storage.Keys.contextHandlers) ?? []
    if let indexToRemove = existingHandlers.index(of: handler) {
      existingHandlers.remove(at: indexToRemove)
    }
    try? instance.storage?.store(object: existingHandlers, withKey: Storage.Keys.contextHandlers)
  }

  /// Un-registers all locally registered ContextHandlers and their associated callbacks
  func unregisterAllLocalHandlers() {

    // Gather local handler ids
    var localHandlerIds: [String] = []
    for (id, handler) in handlers where !handler.remote {
      localHandlerIds.append(id)
    }

    var existingHandlers: [ContextHandler] = instance.storage?.retrieveObject(forKey: Storage.Keys.contextHandlers) ?? []

    // Remove them from the registry and handlers
    for id in localHandlerIds {
      registry.removeValue(forKey: id)
      handlers.removeValue(forKey: id)

      // Write removal updates
      guard let handler = handlers[id] else { continue }
      if let indexToRemove = existingHandlers.index(of: handler) {
        existingHandlers.remove(at: indexToRemove)
      }
    }
    try? instance.storage?.store(object: existingHandlers, withKey: Storage.Keys.contextHandlers)
  }

  /// Returns a Bool indicating whether or not _all_ of the provided contexts are matched.
  ///
  /// - Parameter: context Context list to match against
  func match(context: [Context]) -> ContextMatch {
    let match = ContextMatch()
    for entry in context {
      let _match = state.match(context: entry)
      match.result = _match.result
      if !match.result {
        break
      }
      for (key, val) in _match.info {
        match.info[key] = val
      }
    }
    return match
  }

  /// Returns a Bool indicating whether or not the _any_ of the provided contexts are matched.
  ///
  /// - Parameter: context Context list to match against
  func matchAny(context: [Context]) -> ContextMatch {
    let match = ContextMatch()
    for entry in context {
      let _match = state.match(context: entry)
      if _match.result {
        match.result = true
        for (key, val) in _match.info {
          match.info[key] = val
        }
      }
    }
    return match
  }

  /// Generate current state from core and model output features.
  func update() {
    state.update()
    matchHandlers()
  }

  private func matchHandlers() {

    // Check each handler for a current or delayed match
    for (id, handler) in handlers {
      var updated = handler

      // Depending on if handler is checking for any or all matches, we need to switch our matching test
      var result: ContextMatch
      switch handler.type {
      case .all:
        result = match(context: handler.context)
      case .any:
        result = matchAny(context: handler.context)
      }

      if result.result {
        updated.matchCount += 1

        // Handle timing
        switch handler.timing {
        case .upon:
          if updated.start == nil {
            // Start: Trigger start
            updated.start = now
            trigger(eventType: .start(bounds: .current(start: updated.start!, end: nil)),
                    handler: updated,
                    match: result)
            break
          }
          // Ongoing: Trigger data
          trigger(eventType: .data(bounds: .current(start: updated.start!, end: nil)),
                  handler: updated,
                  match: result)

        case let .after(delay):
          if let notifyStartAfter = handler.notifyStartAfter, updated.start == nil {
            if now.timeIntervalSince(notifyStartAfter) > 0 {
              // Started: Trigger start
              updated.start = now
              trigger(eventType: .start(bounds: .current(start: updated.start!, end: nil)),
                      handler: updated,
                      match: result)
              break
            }
          } else {
            // Set start notify after date
            updated.notifyStartAfter = now.addingTimeInterval(delay.rawValue)
          }
          if let start = updated.start {
            // Ongoing: Trigger data
            trigger(eventType: .data(bounds: .current(start: start, end: nil)),
                    handler: updated,
                    match: result)
          }
        }
      } else {
        if let start = updated.start {
          // Ended: Trigger end
          trigger(eventType: .end(bounds: .past(start: start, end: now)),
                  handler: updated,
                  match: ContextMatch())
        }

        // Reset
        updated.start = nil
        updated.notifyStartAfter = nil
      }

      // Update the global handler reference
      handlers[id] = updated

      // Write change update
      var existingHandlers: [ContextHandler] = instance.storage?.retrieveObject(forKey: Storage.Keys.contextHandlers) ?? []
      if let indexToRemove = existingHandlers.index(of: handler) {
        existingHandlers.remove(at: indexToRemove)
      }
      existingHandlers.append(updated)
      try? instance.storage?.store(object: existingHandlers, withKey: Storage.Keys.contextHandlers)
    }
  }

  private func trigger(eventType: EventType, handler: ContextHandler, match: ContextMatch) {
    let event = ContextEvent(type: eventType, handlerId: handler.id, created: now, info: match.info)
    if let callback = registry[handler.id] {
      callback(event)
    }
    if handler.remote && instance.configuration.syncToServer {
      instance.contextEventQueue?.enqueue(item: event)
    }
  }
}
