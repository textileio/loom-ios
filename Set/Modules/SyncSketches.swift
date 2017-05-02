import RealmSwift
import RxSwift
import RxRealm
import Action

class SyncSketches {

  private let realm: Realm
  private let apiClient: SetAPIClient
  private let reachabilityService: ReachabilityService

  private let disposeBag = DisposeBag()

  private let MinBatchSize = 12
  private let MinBatchSizeNoWifi = 12
  private let MaxBatchSize = 10000

  private lazy var syncSketchesAction: Action<Void, Void> = Action(
    enabledIf: self.reachabilityService.reachability.map { $0.reachable },
    workFactory: { _ -> Observable<Void> in
      return self.syncSketches()
  }
  )

  init(realm: Realm, apiClient: SetAPIClient) {
    self.realm = realm
    self.apiClient = apiClient
    reachabilityService = try! DefaultReachabilityService()

    let actions = realm.objects(SyncAction.self)
    Observable.collection(from: actions)
      .subscribe(onNext: { [weak self]  _ in
        self?.syncSketchesAction.execute()
      })
      .addDisposableTo(disposeBag)
  }

  private func syncSketches() -> Observable<Void> {
    return Observable.just(realm.objects(SyncAction.self).sorted(byKeyPath: "created", ascending: true))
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
            // Get up to max and sync, calling recursively when done
            guard actions.count > 0 else { return Observable.empty() }
            let endCount = min(self.MaxBatchSize, actions.count)
            let actionsToUpload = actions[0..<endCount]
            let actionsArray = Array(actionsToUpload)
            return self.apiClient.syncSketches(actionsArray)
          }
        }
      }
      .flatMap { actions in
        return self.deleteObjects(actions)
      }
      .flatMap { _ in
        return self.syncSketches()
      }
  }

  private func deleteObjects(_ objects: [Object]) -> Observable<Void> {
    return Observable.create { [weak self] observer in
      do {
        try self?.realm.safeWrite {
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
