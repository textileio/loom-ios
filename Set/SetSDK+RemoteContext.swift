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
    contextEventQueue?.dequeue(limit: maxBatchSize) { [unowned self] contextEvents, finish in
      guard contextEvents.count > 0 else {
        finish(.clear)
        completion()
        return
      }
      self.apiClient.uploadContextEvents(events: contextEvents)
        .subscribe(onNext: { [unowned self] _ in
          finish(.clear)
          self.uploadContextEvents(completion: completion)
        }, onError: { _ in
          finish(.reEnqueue)
          completion()
        })
        .disposed(by: self.disposeBag)
    }
  }
}
