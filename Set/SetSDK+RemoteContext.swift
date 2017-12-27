import Foundation

internal extension SetSDK {

  func uploadContextEvents(completion: @escaping () -> Void) {
    let maxBatchSize = 50
    let result = contextEventQueue?.dequeue(limit: maxBatchSize)
    guard let contextEvents = result?.0, contextEvents.count > 0 else {
      result?.1(.clear)
      completion()
      return
    }
    apiClient.uploadContextEvents(events: contextEvents) { response, error in
      // TODO: Get invalid response code handling in here
      if error != nil {
        result?.1(.reEnqueue)
        completion()
        return
      }
      result?.1(.clear)
      self.uploadContextEvents(completion: completion)
    }
  }
}
