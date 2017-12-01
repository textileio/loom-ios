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
    self.apiClient.uploadStreamData(data: data)
      .subscribe(onNext: { [weak self] _ in
        result?.1(.clear)
        self?.uploadStreamData(completion: completion)
      }, onError: { _ in
        result?.1(.reEnqueue)
        completion()
      })
      .disposed(by: self.disposeBag)
  }

}
