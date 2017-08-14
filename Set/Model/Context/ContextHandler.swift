import Foundation

/// Enum describing whether to match _any_ or _all_ contexts
enum ContextHandlerType: String {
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
  let type: ContextHandlerType
  let eventConstraints: [EventConstraint]
  let remote: Bool
  let updated: Int // millis on remote
  var start: Date?
  var matchCount: Int
  var notifyStartAfter: Date?

  public var hashValue: Int {
    return id.hashValue
  }

  init(id: String,
       context: [Context],
       timing: EventTiming = .upon,
       type: ContextHandlerType = .all,
       eventConstraints: [EventConstraint] = [],
       remote: Bool = false,
       updated: Int = 0,
       start: Date? = nil,
       matchCount: Int = 0,
       notifyStartAfter: Date? = nil) {
    self.id = id
    self.context = context
    self.timing = timing
    self.type = type
    self.eventConstraints = eventConstraints
    self.remote = remote
    self.updated = updated
    self.start = start
    self.matchCount = matchCount
    self.notifyStartAfter = notifyStartAfter
  }

  init?(json: [String: Any]) {
    guard let id = json["id"] as? String,
          let typeRaw = json["type"] as? String,
          let type = ContextHandlerType(rawValue: typeRaw),
          let delayInt = json["delay"] as? Int,
          let contextJson = json["context"] as? [String: Any],
          let eventConstraintsJson = json["eventConstraints"] as? [[String: Any]],
          let remote = json["remote"] as? Bool,
          let updated = json["updated"] as? Int
      else { return nil }
    self.id = id
    var context: [Context] = []
    for (name, value) in contextJson {
      if let entry = Context(name: name, value: value) {
        context.append(entry)
      }
    }
    guard context.count > 0 else { return nil }
    self.context = context
    if delayInt == 0 {
      self.timing = .upon
    } else {
      self.timing = .after(delay: EventDelay.nearestCeil(toDelay: TimeInterval(delayInt)))
    }
    self.type = type
    var eventConstraints: [EventConstraint] = []
    for json in eventConstraintsJson {
      if let entry = EventConstraint(json: json) {
        eventConstraints.append(entry)
      }
    }
    self.remote = remote
    self.updated = updated
    self.eventConstraints = eventConstraints
    self.start = nil
    self.matchCount = 0
    self.notifyStartAfter = nil
  }

}
