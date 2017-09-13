import Foundation

internal struct EventContextData {
  let name: String
  let id: String
  let contexts: [String: [FeatureVector]]?
  let version: Int

  init(name: String, id: String = UUID().uuidString, contexts: [String: [FeatureVector]]? = nil, version: Int = 1) {
    self.name = name
    self.id = id
    self.contexts = contexts ?? [:]
    self.version = version
  }
}
