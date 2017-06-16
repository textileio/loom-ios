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

  private let MinBatchSize = 72
  private let MinBatchSizeNoBattery = 3000
  private let MinBatchSizeNoWifi = 3500
  private let MinBatchSizeNoBatteryNoWifi = 5000
  private let MaxBatchSize = 500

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
          // set battery monitoring back to original state
          if !onBattery && !viaWiFi && actions.count < self.MinBatchSizeNoBatteryNoWifi {
            return Observable.empty()
          } else if !onBattery && viaWiFi && actions.count < self.MinBatchSizeNoBattery {
            return Observable.empty()
          } else if onBattery && !viaWiFi && actions.count < self.MinBatchSizeNoWifi {
            return Observable.empty()
          } else if onBattery && viaWiFi && actions.count < self.MinBatchSize {
            return Observable.empty()
          } else {
            let content = UNMutableNotificationContent()
            content.body = "Uploading actions: " + String(actions.count) + ", battery: " + String(onBattery) + ", wifi: " + String(viaWiFi)
            let request = UNNotificationRequest(identifier: "actions_" + String(actions.count), content: content, trigger: nil)
            let center = UNUserNotificationCenter.current()
            center.add(request)
            // Get up to max and sync, calling recursively when done
            guard actions.count > 0 else { return Observable.empty() }
            let endCount = min(self.MaxBatchSize, actions.count)
            let actionsToUpload = actions[0..<endCount]
            let actionsArray = Array(actionsToUpload)
            if self.configuration.syncToServer {
              //syncy
              print(actionsArray.count)
              return self.apiClient.syncSketches(actionsArray)
            } else {
              //syncy
              print(actionsArray.count)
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
    if true { print(objects.count) }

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
