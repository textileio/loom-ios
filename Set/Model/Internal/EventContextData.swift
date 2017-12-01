import Foundation

internal struct EventContextData: Codable {

  let contexts: [String: [[Double]]]?
  let version: Int

  init(contexts: [String: [[Double]]]? = nil, version: Int = 1) {
    self.contexts = contexts ?? [:]
    self.version = version
  }
}

extension EventContextData: Equatable {
  static func ==(lhs: EventContextData, rhs: EventContextData) -> Bool {
    if let lContexts = lhs.contexts, let rContexts = rhs.contexts {
      let equal = NSDictionary(dictionary: lContexts).isEqual(to: rContexts)
      if !equal {
        return false
      }
    } else if (lhs.contexts != nil && rhs.contexts == nil) || (lhs.contexts == nil && rhs.contexts != nil) {
      return false
    }
    return rhs.version == lhs.version
  }
}
