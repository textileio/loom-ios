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
  var matchCount: Int
  var notifyStartAfter: Date?

  public var hashValue: Int {
    return id.hashValue
  }

  init(id: String, context: [Context], timing: EventTiming = .upon, start: Date? = nil, matchCount: Int = 0, notifyStartAfter: Date? = nil) {
    self.id = id
    self.context = context
    self.timing = timing
    self.start = start
    self.matchCount = matchCount
    self.notifyStartAfter = notifyStartAfter
  }
}
