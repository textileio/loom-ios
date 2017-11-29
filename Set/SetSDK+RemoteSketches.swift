import Foundation

internal extension SetSDK {

  func uploadSyncActions(completion: @escaping () -> Void) {
    guard configuration.syncToServer else {
      completion()
      return
    }
    let maxBatchSize = 50
    syncer?.queue.dequeue(limit: maxBatchSize) { [unowned self] actions, finish in
      guard actions.count > 0 else {
        finish(.clear)
        completion()
        return
      }
      self.apiClient.uploadSyncActions(actions: actions)
        .subscribe(onNext: { [unowned self] _ in
          finish(.clear)
          self.uploadSyncActions(completion: completion)
          }, onError: { _ in
            finish(.reEnqueue)
            completion()
        })
        .disposed(by: self.disposeBag)
    }
  }
}
