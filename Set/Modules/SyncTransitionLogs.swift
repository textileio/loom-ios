import RealmSwift
import RxSwift
import RxRealm
import Action

class SyncTransitionLogs {

  private let realm: Realm
  private let apiClient: SetAPIClient
  private let reachabilityService: ReachabilityService

  private let disposeBag = DisposeBag()

  private let MinBatchSize = 1
  private let MinBatchSizeNoWifi = 1
  private let MaxBatchSize = 10000

  private lazy var syncTransitionLogsAction: Action<Void, Void> = Action(
    enabledIf: self.reachabilityService.reachability.map { $0.reachable },
    workFactory: { _ -> Observable<Void> in
      return self.syncTransitionLogs()
  }
  )

  init(realm: Realm, apiClient: SetAPIClient) {
    self.realm = realm
    self.apiClient = apiClient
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
            return self.apiClient.syncTransitionLogs(actionsArray)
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
      DispatchQueue.main.async {
        do {
          try self?.realm.write {
            self?.realm.delete(objects)
            observer.onNext()
            observer.onCompleted()
          }
        } catch {
          observer.onError(error)
        }
      }
      return Disposables.create()
    }
  }
}
