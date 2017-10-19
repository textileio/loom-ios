import Foundation

internal extension SetSDK {

  func uploadSyncActions(completion: @escaping () -> Void) {
    let maxBatchSize = 100

    guard configuration.syncToServer else {
      completion()
      return
    }

    guard let results = realm.value?.objects(SyncAction.self),
          results.count > 0 else {
      completion()
      return
    }
    let endCount = min(maxBatchSize, results.count)
    let actions: [SyncAction] = Array(results[0..<endCount])
    guard actions.count > 0 else {
      completion()
      return
    }

    apiClient.uploadSyncActions(actions: actions)
      .subscribe(onNext: { [weak self] _ in
        let deletable = actions.filter { data in
          return !data.isInvalidated
        }
        try! self?.realm.value?.safeWrite {
          self?.realm.value?.delete(deletable)
        }
        if results.count > actions.count {
          self?.uploadSyncActions(completion: completion)
        } else {
          completion()
        }
      }, onError: { _ in
        completion()
      })
      .disposed(by: disposeBag)
  }
}
