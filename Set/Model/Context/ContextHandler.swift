import Foundation

internal struct ContextHandler: Sketchable {

  static func ==(lhs: ContextHandler, rhs: ContextHandler) -> Bool {
    return lhs.id == rhs.id
  }

  static func !=(lhs: ContextHandler, rhs: ContextHandler) -> Bool {
    return !(lhs.id == rhs.id)
  }

  let id: String
  let context: [Context]
  let timing: NotificationTiming
  let matched: Date?
  let matchCount: Int
  let notified: Bool
  let notifyAfter: Date?

  public var hashValue: Int {
    return id.hashValue
  }

  init(id: String, context: [Context], timing: NotificationTiming = .upon, matched: Date? = nil, matchCount: Int = 0, notified: Bool = false, notifyAfter: Date? = nil) {
    self.id = id
    self.context = context
    self.timing = timing
    self.matched = matched
    self.matchCount = matchCount
    self.notified = notified
    self.notifyAfter = notifyAfter
  }

  func update(matched: Date) -> ContextHandler {
    return ContextHandler(id: id, context: context, timing: timing, matched: matched, matchCount: matchCount + 1, notified: notified, notifyAfter: notifyAfter)
  }

  func update(notifyAfter: Date?) -> ContextHandler {
    return ContextHandler(id: id, context: context, timing: timing, matched: matched, matchCount: matchCount, notified: notified, notifyAfter: notifyAfter)
  }

  func update(notified: Bool) -> ContextHandler {
    return ContextHandler(id: id, context: context, timing: timing, matched: matched, matchCount: matchCount, notified: notified, notifyAfter: notifyAfter)
  }
}
