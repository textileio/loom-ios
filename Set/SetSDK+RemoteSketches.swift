import Foundation

internal extension SetSDK {

  func uploadSyncActions(completion: @escaping () -> Void) {
    let maxBatchSize = 50
    let result = syncer?.queue.dequeue(limit: maxBatchSize)
    guard let actions = result?.0, actions.count > 0 else {
      result?.1(.clear)
      completion()
      return
    }
    self.apiClient.uploadSyncActions(actions: actions)
      .subscribe(onNext: { [weak self] _ in
        result?.1(.clear)
        self?.uploadSyncActions(completion: completion)
      }, onError: { _ in
        result?.1(.reEnqueue)
        completion()
      })
      .disposed(by: self.disposeBag)
  }
}
