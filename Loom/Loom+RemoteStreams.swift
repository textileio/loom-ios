import Foundation

internal extension Loom {

  func uploadStreamData(completion: @escaping () -> Void) {
    let maxBatchSize = 500
    let result = streamPersister?.queue.dequeue(limit: maxBatchSize)
    guard let data = result?.0, data.count > 0 else {
      result?.1(.clear)
      completion()
      return
    }
    apiClient?.uploadStreamData(data: data) { response, error in
      if error != nil {
        result?.1(.reEnqueue)
        completion()
        return
      }
      if let response = response, !response.successfulResponseCode() {
        result?.1(.reEnqueue)
        completion()
        return
      }
      result?.1(.clear)
      self.uploadStreamData(completion: completion)
    }
  }

  func uploadFeatureSets(completion: @escaping () -> Void) {
    let maxBatchSize = 50
    let result = featureSetsQueue?.dequeue(limit: maxBatchSize)
    guard let data = result?.0, data.count > 0 else {
      result?.1(.clear)
      completion()
      return
    }
    let featureSets = data.flatMap { data -> [String : Any]? in
      return (try? JSONSerialization.jsonObject(with: data, options: .allowFragments) as? [String : Any]) ?? nil
    }
    guard featureSets.count > 0 else {
      result?.1(.clear)
      completion()
      return
    }
    apiClient?.uploadFeatureSets(featureSets) { response, error in
      if error != nil {
        result?.1(.reEnqueue)
        completion()
        return
      }
      if let response = response, !response.successfulResponseCode() {
        result?.1(.reEnqueue)
        completion()
        return
      }
      result?.1(.clear)
      self.uploadFeatureSets(completion: completion)
    }
  }

  func uploadJsContextErrors(completion: @escaping () -> Void) {
    let maxBatchSize = 100
    let result = jsContextErrorsQueue?.dequeue(limit: maxBatchSize)
    guard let data = result?.0, data.count > 0 else {
      result?.1(.clear)
      completion()
      return
    }
    let events = data.flatMap { String(data: $0, encoding: .utf8) }
    loggly.logEvents(events, withTag: "jscontext-errors") { error in
      if error != nil {
        result?.1(.reEnqueue)
        completion()
        return
      }
      result?.1(.clear)
      self.uploadJsContextErrors(completion: completion)
    }
  }
}
