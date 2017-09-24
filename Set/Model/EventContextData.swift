import Foundation

internal struct EventContextData {
  let id: String
  let name: String
  let contexts: [String: [[Double]]]?
  let version: Int

  init(id: String = UUID().uuidString, name: String, contexts: [String: [[Double]]]? = nil, version: Int = 1) {
    self.id = id
    self.name = name
    self.contexts = contexts ?? [:]
    self.version = version
  }
}
