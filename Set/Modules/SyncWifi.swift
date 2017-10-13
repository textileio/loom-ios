//import RealmSwift
//import UIKit
//
//internal final class SyncWifi: Updatable {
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
//  private let maxBatchSize = 100
//
//  private lazy var syncWifiAction: Action<Void, Void> = Action(
//    workFactory: { [unowned self] _ -> Observable<Void> in
//      return self.syncWifi()
//    }
//  )
//
//  func update() {
//    syncWifiAction.execute(())
//  }
//
//  init(configuration: Configuration) {
//    self.configuration = configuration
//    self.realm = try! Realm(configuration: configuration.realmConfig)
//    self.apiClient = configuration.network.apiClient
//  }
//
//  private func syncWifi() -> Observable<Void> {
//    return Observable.just(realm.objects(RealmWifiVisitsEvent.self).filter("synced == false"))
//      .flatMap { [weak self] wifi -> Observable<[RealmWifiVisitsEvent]> in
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
//        if willSync && !onBattery && !onWifi && wifi.count < self.minBatchSizeNoBatteryNoWifi {
//          return Observable.empty()
//        } else if willSync && !onBattery && onWifi && wifi.count < self.minBatchSizeNoBattery {
//          return Observable.empty()
//        } else if willSync && onBattery && !onWifi && wifi.count < self.minBatchSizeNoWifi {
//          return Observable.empty()
//        } else if willSync && onBattery && onWifi && wifi.count < self.minBatchSize {
//          return Observable.empty()
//        } else if !willSync && wifi.count < self.minBatchSize {
//          // only ensures that on non-sync it behaves with minbatch
//          return Observable.empty()
//        } else {
//          // Get up to max wifi and sync, calling recursively when done
//          guard wifi.count > 0 else { return Observable.empty() }
//          let endCount = min(self.maxBatchSize, wifi.count)
//          let wifiToUpload = wifi[0..<endCount]
//          let wifiArray = Array(wifiToUpload)
//          if willSync {
//            return self.apiClient.uploadWifi(wifiArray)
//          } else {
//            return Observable.just(wifiArray)
//          }
//        }
//      }
//      .flatMap { [unowned self] wifi in
//        return self.markSynced(wifi)
//      }
//      .flatMap { [unowned self] _ in
//        return self.cleanUp()
//      }
//      .flatMap { [unowned self] _ in
//        return self.syncWifi()
//    }
//  }
//
//  private func markSynced(_ wifi: [RealmWifiVisitsEvent]) -> Observable<Void> {
//    return Observable.create { [weak self] observer in
//      do {
//        try self?.realm.safeWrite {
//          for wifi in wifi {
//            wifi.synced = true
//          }
//          observer.onNext(())
//          observer.onCompleted()
//        }
//      } catch {
//        observer.onError(error)
//      }
//      return Disposables.create()
//    }
//  }
//
//  private func cleanUp() -> Observable<Void> {
//    return Observable.create { [weak self] observer in
//      if let objects = self?.realm.objects(RealmWifiVisitsEvent.self)
//        .filter("synced == true") {
//        do {
//          try self?.realm.safeWrite {
//            self?.realm.delete(objects)
//            observer.onNext(())
//            observer.onCompleted()
//          }
//        } catch {
//          observer.onError(error)
//        }
//      } else {
//        observer.onNext(())
//        observer.onCompleted()
//      }
//      return Disposables.create()
//    }
//  }
//
//}
