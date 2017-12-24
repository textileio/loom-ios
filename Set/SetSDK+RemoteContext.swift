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
    self.apiClient.uploadContextEvents(events: contextEvents)
      .subscribe(onNext: { [weak self] _ in
        result?.1(.clear)
        self?.uploadContextEvents(completion: completion)
      }, onError: { _ in
        result?.1(.reEnqueue)
        completion()
      })
      .disposed(by: self.disposeBag)
  }
}
