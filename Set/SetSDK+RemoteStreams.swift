import Foundation

internal extension SetSDK {

  func uploadStreamData(completion: @escaping () -> Void) {
    let maxBatchSize = 500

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
    let data: [StreamData] = Array(results[0..<endCount])
    guard data.count > 0 else {
      completion()
      return
    }

    apiClient.uploadStreamData(data: data)
      .subscribe(onNext: { [weak self] _ in
        let deletable = data.filter { data in
          return !data.isInvalidated
        }
        try! self?.realm.value?.safeWrite {
          self?.realm.value?.delete(deletable)
        }
        if results.count > data.count {
          self?.uploadStreamData(completion: completion)
        } else {
          completion()
        }
      }, onError: { _ in
        completion()
      })
      .disposed(by: disposeBag)
  }
}
