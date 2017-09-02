import Foundation
import RxSwift

extension SetSDK {

  internal func getRemoteContextHandlers(force: Bool = false, completion: @escaping () -> Void = { _ in }) {
    if !force {
      let lastSeen = latestUserInfo.value.lastSeen ?? Date.longAgo
      guard now.timeIntervalSince(lastSeen) > SetSDK.touchInterval else {
        return completion()
      }
    }

    apiClient.getRemoteContextHandlers()
      .subscribe(onNext: { [weak self] handlers in
        SetSDK.trackWithSegment(event: "Got recipes")
        guard let `self` = self else { return completion() }
        self.contextManager.registerRemoteHandlers(handlers: handlers)
        self.latestUserInfo.value = self.latestUserInfo.value.update(lastSeen: now)
        completion()
      }, onError: { _ in
        completion()
      })
      .disposed(by: disposeBag)
  }

  internal func uploadContextEvents(completion: @escaping () -> Void) {
    guard let results = realm.value?.objects(RealmContextEvent.self).filter("pending == false"),
          results.count > 0
      else {
      return completion()
    }
    let events = Array(results)

    try! realm.value?.safeWrite {
      for event in events {
        print(event.id)
        event.pending = true
      }
    }

    apiClient.uploadContextEvents(events: events)
      .subscribe(onNext: { [weak self] _ in
        SetSDK.trackWithSegment(event: "Sent context events")
        let bounds: [RealmBounds] = events.map { $0.bounds }.flatMap { $0 }
        try! self?.realm.value?.safeWrite {
          self?.realm.value?.delete(events)
          self?.realm.value?.delete(bounds)
        }
        completion()
      }, onError: { [weak self] _ in
        try! self?.realm.value?.safeWrite {
          for event in events {
            event.pending = false
          }
        }
        completion()
      })
      .disposed(by: disposeBag)
  }

  internal func getPoints() -> Observable<([Point], RealmChangeset?)> {
    return realm.asObservable()
      .filter { $0 != nil }
      .map { $0! }
      .flatMap { realm in
        Observable.changeset(ofCollection: realm.objects(RealmPoint.self))
      }
      .map { (points, changeset) in
        return (points.map { Point(persisted: $0) }, changeset)
      }
  }

}
