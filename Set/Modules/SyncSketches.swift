import RealmSwift
import UIKit

internal final class SyncSketches: Updatable {

  private let configuration: Configuration
  private let realm: Realm
  private let apiClient: SetAPIClient
  private let disposeBag = DisposeBag()
  private let maxBatchSize = 50

  private let maxInterval: TimeInterval = 10
  private var started: Date = now

  private lazy var syncAction: Action<Void, Void> = Action(
    workFactory: { [unowned self] _ -> Observable<Void> in
      return self.sync()
    }
  )

  func update() {
    started = now
    syncAction.execute(())
  }

  init(configuration: Configuration) {
    self.configuration = configuration
    self.realm = try! Realm(configuration: configuration.realmConfig)
    self.apiClient = configuration.network.apiClient
  }

  private func sync() -> Observable<Void> {
    return Observable.just(realm.objects(SyncAction.self))
      .flatMap { [weak self] actions -> Observable<[SyncAction]> in
        guard let `self` = self, actions.count > 0 else {
          return Observable.empty()
        }
        if case .place = SetSDK.instance.wifiLocationState.currentState.value {}
        else {
          return Observable.empty()
        }

        let endCount = min(self.maxBatchSize, actions.count)
        let actionsArray = Array(actions[0..<endCount])

        guard actionsArray.count > 0 else {
          return Observable.empty()
        }

        guard self.configuration.syncToServer else {
          return Observable.just(actionsArray)
        }

        return self.apiClient.syncSketches(actionsArray)
      }
      .flatMap { [unowned self] actions in
        return self.delete(actions)
      }
      .flatMap { [unowned self] _ in
        return self.started.timeIntervalSince(now) < self.maxInterval ? self.sync() : Observable.empty()
      }
  }

  private func delete(_ actions: [SyncAction]) -> Observable<Void> {
    return Observable.create { [weak self] observer in
      do {
        try self?.realm.safeWrite {
          self?.realm.delete(actions)
          observer.onNext(())
          observer.onCompleted()
        }
      } catch {
        observer.onError(error)
      }
      return Disposables.create()
    }
  }
}
