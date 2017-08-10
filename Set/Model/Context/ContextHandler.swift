import Foundation

/// Enum describing whether to match _any_ or _all_ contexts
enum ContextHandlerType {
  case all
  case any
}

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
  var type: ContextHandlerType
  var start: Date?
  var matchCount: Int
  var notifyStartAfter: Date?

  public var hashValue: Int {
    return id.hashValue
  }

  init(id: String, context: [Context], timing: EventTiming = .upon, type: ContextHandlerType = .all,
       start: Date? = nil, matchCount: Int = 0, notifyStartAfter: Date? = nil) {
    self.id = id
    self.context = context
    self.timing = timing
    self.type = type
    self.start = start
    self.matchCount = matchCount
    self.notifyStartAfter = notifyStartAfter
  }
}
