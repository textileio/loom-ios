import RealmSwift
import RxSwift
import UIKit
import UserNotifications

class SyncSketches {

  private let configuration: SetConfiguration
  private let realm: Realm
  private let apiClient: SetAPIClient
  private let reachabilityService: ReachabilityService

  private let disposeBag = DisposeBag()

  private let MinBatchSize = 50
  private let MinBatchSizeNoBattery = 5000
  private let MinBatchSizeNoWifi = 5000
  private let MinBatchSizeNoBatteryNoWifi = 8000
  private let MaxBatchSize = 50

  private lazy var syncSketchesAction: Action<Void, Void> = Action(
    enabledIf: self.reachabilityService.reachability.map { $0.reachable },
    workFactory: { [unowned self] _ -> Observable<Void> in
      return self.syncSketches()
  }
  )

  init(configuration: SetConfiguration) {
    self.configuration = configuration
    self.realm = try! Realm(configuration: configuration.realmConfig)
    self.apiClient = configuration.network.apiClient
    reachabilityService = try! DefaultReachabilityService()

    let actions = realm.objects(SyncAction.self)
    Observable.of(collection: actions)
      .subscribe(onNext: { [weak self]  _ in
        self?.syncSketchesAction.execute()
      })
      .addDisposableTo(disposeBag)
  }

  private func syncSketches() -> Observable<Void> {
    return Observable.just(realm.objects(SyncAction.self).sorted(byKeyPath: "created", ascending: true))
      .withLatestFrom(reachabilityService.reachability) { $0 }
      .flatMap { [weak self] actions, reachabilityStatus -> Observable<[SyncAction]> in
        guard let `self` = self else { return Observable.empty() }
        switch reachabilityStatus {
        case .unreachable:
          return Observable.empty() // This could throw an error?
        case .reachable(let viaWiFi):
          // monitor battery for a second
          let originalStatus = UIDevice.current.isBatteryMonitoringEnabled
          UIDevice.current.isBatteryMonitoringEnabled = true
          let onBattery = UIDevice.current.batteryState.rawValue >= 2
          UIDevice.current.isBatteryMonitoringEnabled = originalStatus
          let willSync = self.configuration.syncToServer
          // set battery monitoring back to original state
          if willSync && !onBattery && !viaWiFi && actions.count < self.MinBatchSizeNoBatteryNoWifi {
            return Observable.empty()
          } else if willSync && !onBattery && viaWiFi && actions.count < self.MinBatchSizeNoBattery {
            return Observable.empty()
          } else if willSync && onBattery && !viaWiFi && actions.count < self.MinBatchSizeNoWifi {
            return Observable.empty()
          } else if willSync && onBattery && viaWiFi && actions.count < self.MinBatchSize {
            return Observable.empty()
          } else if !willSync && actions.count < self.MinBatchSize {
            // only ensures that on non-sync it behaves with minbatch
            return Observable.empty()
          } else {
            // Get up to max and sync, calling recursively when done
            guard actions.count > 0 else { return Observable.empty() }
            let endCount = min(self.MaxBatchSize, actions.count)
            let actionsToUpload = actions[0..<endCount]
            let actionsArray = Array(actionsToUpload)
            if willSync {
              return self.apiClient.syncSketches(actionsArray)
            } else {
              return Observable.just(actionsArray)
            }
          }
        }
      }
      .flatMap { [unowned self] actions in
        return self.deleteObjects(actions)
      }
      .flatMap { [unowned self] _ in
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
