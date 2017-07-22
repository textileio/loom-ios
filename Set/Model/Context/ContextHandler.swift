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
  let timing: EventTiming
  var start: Date?
  var end: Date?
  var matched: Bool
  var matchCount: Int
  var notifyStartAfter: Date?

  public var hashValue: Int {
    return id.hashValue
  }

  init(id: String, context: [Context], timing: EventTiming = .upon, start: Date? = nil, end: Date? = nil, matched: Bool = false, matchCount: Int = 0, notifyStartAfter: Date? = nil) {
    self.id = id
    self.context = context
    self.timing = timing
    self.start = start
    self.end = end
    self.matched = matched
    self.matchCount = matchCount
    self.notifyStartAfter = notifyStartAfter
  }
}
