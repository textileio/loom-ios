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

  func match(_ match: Bool) -> ContextHandler {
    if match {
      return ContextHandler(id: id, context: context, timing: timing, matched: Date(), matchCount: matchCount + 1, notified: notified, notifyAfter: notifyAfter)
    } else {
      return ContextHandler(id: id, context: context, timing: timing, matched: matched, matchCount: matchCount, notified: false, notifyAfter: nil)
    }
  }

  func update(notifyAfter: Date) -> ContextHandler {
    return ContextHandler(id: id, context: context, timing: timing, matched: matched, matchCount: matchCount, notified: false, notifyAfter: notifyAfter)
  }

  func update(notified: Bool) -> ContextHandler {
    return ContextHandler(id: id, context: context, timing: timing, matched: matched, matchCount: matchCount, notified: true, notifyAfter: notifyAfter)
  }
}
