import Foundation

internal extension SetSDK {

  func uploadStreamData(completion: @escaping () -> Void) {
    let maxBatchSize = 100

    guard configuration.syncToServer else {
      completion()
      return
    }

    guard let results = realm.value?.objects(StreamData.self),
          results.count > 0 else {
      completion()
      return
    }
    let endCount = min(maxBatchSize, results.count)
    let data = Array(results[0..<endCount])
    guard data.count > 0 else {
      completion()
      return
    }

    apiClient.uploadStreamData(data: data)
      .subscribe(onNext: { [weak self] _ in
        do {
          try self?.realm.value?.safeWrite {
            self?.realm.value?.delete(data)
          }
        } catch {
          // Object may have already been deleted.
        }
        completion()
      }, onError: { _ in
        completion()
      })
      .disposed(by: disposeBag)
  }
}
