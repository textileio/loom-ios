import Foundation

internal struct EventContextData {

  let contexts: [String: [[Double]]]?
  let version: Int

  init(contexts: [String: [[Double]]]? = nil, version: Int = 1) {
    self.contexts = contexts ?? [:]
    self.version = version
  }
}
