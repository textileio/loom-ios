import Foundation

internal struct ContextData: Sketchable {
  let id: String
  let matchCount: Int
  let latestMatch: Date?
  let validAfter: Date?

  public var hashValue: Int {
    return id.hashValue
  }

  init(id: String, matchCount: Int = 0, latestMatch: Date? = nil, validAfter: Date? = nil) {
    self.id = id
    self.matchCount = matchCount
    self.latestMatch = latestMatch
    self.validAfter = validAfter
  }

  func incrementMatchCount() -> ContextData {
    return ContextData(id: id, matchCount: matchCount + 1, latestMatch: Date(), validAfter: validAfter)
  }

  func update(validAfter: Date?) -> ContextData {
    return ContextData(id: id, matchCount: matchCount, latestMatch: latestMatch, validAfter: validAfter)
  }
}

// MARK: Hashable

/// Hashable: Equal operator
internal func == (lhs: ContextData, rhs: ContextData) -> Bool {
  return lhs.id == rhs.id
}

/// Hashable: Not-equal operator
internal func != (lhs: ContextData, rhs: ContextData) -> Bool {
  return !(lhs.id == rhs.id)
}
