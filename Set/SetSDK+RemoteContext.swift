import Foundation

internal extension SetSDK {

  func checkRemoteContextHandlers(forceGet: Bool = false, completion: @escaping () -> Void = {  }) {
    if !forceGet {
      let lastSeen = latestUserInfo.value.lastSeen ?? Date.distantPast
      guard now.timeIntervalSince(lastSeen) > SetSDK.touchInterval else {
        completion()
        return
      }
    }

    apiClient.getRemoteContextHandlers()
      .subscribe(onNext: { [weak self] handlers in
        guard let `self` = self else { return completion() }
        self.contextManager.registerRemoteHandlers(handlers: handlers)
        self.latestUserInfo.value = self.latestUserInfo.value.update(lastSeen: now)
        completion()
      }, onError: { _ in
        completion()
      })
      .disposed(by: disposeBag)
  }

  func uploadContextEvents(completion: @escaping () -> Void) {
    let maxBatchSize = 50

    guard let results = realm.value?.objects(RealmContextEvent.self),
          results.count > 0 else {
      completion()
      return
    }
    let endCount = min(maxBatchSize, results.count)
    let events: [RealmContextEvent] = Array(results[0..<endCount])
    guard events.count > 0 else {
      completion()
      return
    }

    apiClient.uploadContextEvents(events: events)
      .subscribe(onNext: { [weak self] _ in
        let deletable = events.filter { event in
          return !event.isInvalidated
        }
        let deletableBounds: [RealmBounds] = deletable.map { $0.bounds }.flatMap { $0 }
        try! self?.realm.value?.safeWrite {
          self?.realm.value?.delete(deletable)
          self?.realm.value?.delete(deletableBounds)
        }
        if results.count > events.count {
          self?.uploadContextEvents(completion: completion)
        } else {
          completion()
        }
      }, onError: { _ in
        completion()
      })
      .disposed(by: disposeBag)
  }
}
