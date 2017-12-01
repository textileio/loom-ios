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
    let maxBatchSize = 50
    let result = contextEventQueue?.dequeue(limit: maxBatchSize)
    guard let contextEvents = result?.0, contextEvents.count > 0 else {
      result?.1(.clear)
      completion()
      return
    }
    self.apiClient.uploadContextEvents(events: contextEvents)
      .subscribe(onNext: { [weak self] _ in
        result?.1(.clear)
        self?.uploadContextEvents(completion: completion)
      }, onError: { _ in
        result?.1(.reEnqueue)
        completion()
      })
      .disposed(by: self.disposeBag)
  }
}
