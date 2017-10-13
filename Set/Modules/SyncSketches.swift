//import RealmSwift
//import UIKit
//
//internal final class SyncSketches: Updatable {
//
//  private let configuration: Configuration
//  private let realm: Realm
//  private let apiClient: SetAPIClient
//
//  private let disposeBag = DisposeBag()
//
//  private let minBatchSize = 1
//  private let minBatchSizeNoBattery = 4000
//  private let minBatchSizeNoWifi = 6000
//  private let minBatchSizeNoBatteryNoWifi = 8000
//  private let maxBatchSize = 10
//
//  private lazy var syncSketchesAction: Action<Void, Void> = Action(
//    workFactory: { [unowned self] _ -> Observable<Void> in
//      return self.syncSketches()
//    }
//  )
//
//  func update() {
//    syncSketchesAction.execute(())
//  }
//
//  init(configuration: Configuration) {
//    self.configuration = configuration
//    self.realm = try! Realm(configuration: configuration.realmConfig)
//    self.apiClient = configuration.network.apiClient
//  }
//
//  private func syncSketches() -> Observable<Void> {
//    return Observable.just(realm.objects(SyncAction.self).sorted(byKeyPath: "created", ascending: true))
//      .flatMap { [weak self] actions -> Observable<[SyncAction]> in
//        guard let `self` = self else { return Observable.empty() }
//        var onWifi = false
//        if case .place = SetSDK.instance.wifiLocationState.currentState.value {
//          onWifi = true
//        }
//        // monitor battery for a second
//        let originalStatus = UIDevice.current.isBatteryMonitoringEnabled
//        UIDevice.current.isBatteryMonitoringEnabled = true
//        let onBattery = UIDevice.current.batteryState.rawValue >= 2
//        UIDevice.current.isBatteryMonitoringEnabled = originalStatus
//        let willSync = self.configuration.syncToServer
//        // set battery monitoring back to original state
//        if willSync && !onBattery && !onWifi && actions.count < self.minBatchSizeNoBatteryNoWifi {
//          return Observable.empty()
//        } else if willSync && !onBattery && onWifi && actions.count < self.minBatchSizeNoBattery {
//          return Observable.empty()
//        } else if willSync && onBattery && !onWifi && actions.count < self.minBatchSizeNoWifi {
//          return Observable.empty()
//        } else if willSync && onBattery && onWifi && actions.count < self.minBatchSize {
//          return Observable.empty()
//        } else if !willSync && actions.count < self.minBatchSize {
//          // only ensures that on non-sync it behaves with minbatch
//          return Observable.empty()
//        } else {
//          // Get up to max and sync, calling recursively when done
//          guard actions.count > 0 else { return Observable.empty() }
//          let endCount = min(self.maxBatchSize, actions.count)
//          let actionsToUpload = actions[0..<endCount]
//          let actionsArray = Array(actionsToUpload)
//          if willSync {
//            return self.apiClient.syncSketches(actionsArray)
//          } else {
//            return Observable.just(actionsArray)
//          }
//        }
//      }
//      .flatMap { [unowned self] actions in
//        return self.deleteObjects(actions)
//      }
//      .flatMap { [unowned self] _ in
//        return self.syncSketches()
//      }
//  }
//
//  private func deleteObjects(_ objects: [Object]) -> Observable<Void> {
//    return Observable.create { [weak self] observer in
//      do {
//        try self?.realm.safeWrite {
//          self?.realm.delete(objects)
//          observer.onNext(())
//          observer.onCompleted()
//        }
//      } catch {
//        observer.onError(error)
//      }
//      return Disposables.create()
//    }
//  }
//}
