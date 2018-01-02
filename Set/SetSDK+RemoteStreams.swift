import Foundation

internal extension SetSDK {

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
      if let response = response, !response.successfulResponseCode {
        result?.1(.reEnqueue)
        completion()
        return
      }
      result?.1(.clear)
      self.uploadStreamData(completion: completion)
    }
  }

}
