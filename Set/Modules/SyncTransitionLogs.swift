import RealmSwift
import RxSwift
import RxRealm
import Action

class SyncTransitionLogs {

  let realm: Realm
  let userId: String

  let disposeBag = DisposeBag()

  private let MinBatchSize = 1
  private let MinBatchSizeNoWifi = 1
  private let MaxBatchSize = 10000

  private let reachabilityService: ReachabilityService
  private let apiClient = SetAPIClient.instance

  private lazy var syncTransitionLogsAction: Action<Void, Void> = Action(
    enabledIf: self.reachabilityService.reachability.map { $0.reachable },
    workFactory: { _ -> Observable<Void> in
      return self.syncTransitionLogs()
  }
  )

  init(realm: Realm, userId: String) {
    self.realm = realm
    self.userId = userId
    reachabilityService = try! DefaultReachabilityService()

    let transitionLogActions = realm.objects(SyncAction.self)
      .filter("type == %@", SyncableType.transitionLog.rawValue)
    Observable.collection(from: transitionLogActions)
      .subscribe(onNext: { [weak self]  _ in
        self?.syncTransitionLogsAction.execute()
      })
      .addDisposableTo(disposeBag)
  }

  private func syncTransitionLogs() -> Observable<Void> {
    return Observable.just(realm.objects(SyncAction.self)
      .filter("type == %@", SyncableType.transitionLog.rawValue))
      .withLatestFrom(reachabilityService.reachability) { $0 }
      .flatMap { actions, reachabilityStatus -> Observable<[SyncAction]> in
        switch reachabilityStatus {
        case .unreachable:
          return Observable.empty() // This could throw an error?
        case .reachable(let viaWiFi):
          if !viaWiFi && actions.count < self.MinBatchSizeNoWifi {
            return Observable.empty()
          } else if viaWiFi && actions.count < self.MinBatchSize {
            return Observable.empty()
          } else {
            // Get up to max point and sync, calling recursively when done
            guard actions.count > 0 else { return Observable.empty() }
            let endCount = min(self.MaxBatchSize, actions.count)
            let actionsToUpload = actions[0..<endCount]
            let actionsArray = Array(actionsToUpload)
            return self.apiClient.syncTransitionLogs(actionsArray, forUserId: self.userId)
          }
        }
      }
      .flatMap { actions in
        return self.deleteObjects(actions)
      }
      .flatMap { _ in
        return self.syncTransitionLogs()
      }
  }

  private func deleteObjects(_ objects: [Object]) -> Observable<Void> {
    return Observable.create { [weak self] observer in
      do {
        try self?.realm.write {
          self?.realm.delete(objects)
          observer.onNext()
          observer.onCompleted()
        }
      } catch {
        observer.onError(error)
      }
      return Disposables.create()
    }
  }
}
