import Foundation

internal extension SetSDK {

  func uploadStreamData(completion: @escaping () -> Void) {
    guard configuration.syncToServer else {
      completion()
      return
    }
    let maxBatchSize = 500
    streamPersister?.queue.dequeue(limit: maxBatchSize) { [unowned self] data, finish in
      guard data.count > 0 else {
        finish(.clear)
        completion()
        return
      }
      self.apiClient.uploadStreamData(data: data)
        .subscribe(onNext: { [weak self] _ in
          finish(.clear)
          self?.uploadStreamData(completion: completion)
        }, onError: { _ in
          finish(.reEnqueue)
          completion()
        })
        .disposed(by: self.disposeBag)
    }
  }
}
