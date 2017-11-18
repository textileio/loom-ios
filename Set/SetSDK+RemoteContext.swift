import Foundation

internal extension SetSDK {

  func checkRemoteContextHandlers(forceGet: Bool = false, completion: @escaping () -> Void = {  }) {
    guard configuration.syncToServer else {
      completion()
      return
    }
    if !forceGet {
      let lastSeen = userInfo.lastSeen ?? Date.distantPast
      guard now.timeIntervalSince(lastSeen) > SetSDK.touchInterval else {
        completion()
        return
      }
    }
    update(lastSeen: now)

    apiClient.getRemoteContextHandlers()
      .subscribe(onNext: { [weak self] handlers in
        guard let `self` = self else {
          completion()
          return
        }
        self.contextManager.registerRemoteHandlers(handlers: handlers)
        completion()
      }, onError: { _ in
        completion()
      })
      .disposed(by: disposeBag)
  }

  func uploadContextEvents(completion: @escaping () -> Void) {
    guard configuration.syncToServer else {
      completion()
      return
    }
    let maxBatchSize = 50

    let results = realm.objects(RealmContextEvent.self)
    guard results.count > 0 else {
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
        try! self?.realm.safeWrite {
          self?.realm.delete(deletable)
          self?.realm.delete(deletableBounds)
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
