import RealmSwift
import RxSwift
import UIKit

class SyncWifi {

  private let configuration: Configuration
  private let realm: Realm
  private let apiClient: SetAPIClient
  private let reachabilityService: ReachabilityService

  private let disposeBag = DisposeBag()

  private let MinBatchSize = 1
  private let MinBatchSizeNoBattery = 4000
  private let MinBatchSizeNoWifi = 6000
  private let MinBatchSizeNoBatteryNoWifi = 8000
  private let MaxBatchSize = 100

  private lazy var syncWifiAction: Action<Void, Void> = Action(
    enabledIf: self.reachabilityService.reachability.map { $0.reachable },
    workFactory: { [unowned self] _ -> Observable<Void> in
      return self.syncWifi()
    }
  )

  init(configuration: Configuration) {
    self.configuration = configuration
    self.realm = try! Realm(configuration: configuration.realmConfig)
    self.apiClient = configuration.network.apiClient
    reachabilityService = try! DefaultReachabilityService()

    let wifi = realm.objects(RealmWifiVisitsEvent.self)
    Observable.of(collection: wifi)
      .subscribe(onNext: { [weak self]  _ in
        self?.syncWifiAction.execute()
      })
      .addDisposableTo(disposeBag)
  }

  private func syncWifi() -> Observable<Void> {
    return Observable.just(realm.objects(RealmWifiVisitsEvent.self).filter("synced == false"))
      .withLatestFrom(reachabilityService.reachability) { $0 }
      .flatMap { [weak self] wifi, reachabilityStatus -> Observable<[RealmWifiVisitsEvent]> in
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
          if willSync && !onBattery && !viaWiFi && wifi.count < self.MinBatchSizeNoBatteryNoWifi {
            return Observable.empty()
          } else if willSync && !onBattery && viaWiFi && wifi.count < self.MinBatchSizeNoBattery {
            return Observable.empty()
          } else if willSync && onBattery && !viaWiFi && wifi.count < self.MinBatchSizeNoWifi {
            return Observable.empty()
          } else if willSync && onBattery && viaWiFi && wifi.count < self.MinBatchSize {
            return Observable.empty()
          } else if !willSync && wifi.count < self.MinBatchSize {
            // only ensures that on non-sync it behaves with minbatch
            return Observable.empty()
          } else {
            // Get up to max wifi and sync, calling recursively when done
            guard wifi.count > 0 else { return Observable.empty() }
            let endCount = min(self.MaxBatchSize, wifi.count)
            let wifiToUpload = wifi[0..<endCount]
            let wifiArray = Array(wifiToUpload)
            if willSync {
              return self.apiClient.uploadWifi(wifiArray)
            } else {
              return Observable.just(wifiArray)
            }
          }
        }
      }
      .flatMap { [unowned self] wifi in
        return self.markSynced(wifi)
      }
      .flatMap { [unowned self] _ in
        return self.cleanUp()
      }
      .flatMap { [unowned self] _ in
        return self.syncWifi()
    }
  }

  private func markSynced(_ wifi: [RealmWifiVisitsEvent]) -> Observable<Void> {
    return Observable.create { [weak self] observer in
      do {
        try self?.realm.safeWrite {
          for wifi in wifi {
            wifi.synced = true
          }
          observer.onNext()
          observer.onCompleted()
        }
      } catch {
        observer.onError(error)
      }
      return Disposables.create()
    }
  }

  private func cleanUp() -> Observable<Void> {
    return Observable.create { [weak self] observer in
      if let objects = self?.realm.objects(RealmWifiVisitsEvent.self)
        .filter("synced == true") {
        do {
          try self?.realm.safeWrite {
            self?.realm.delete(objects)
            observer.onNext()
            observer.onCompleted()
          }
        } catch {
          observer.onError(error)
        }
      } else {
        observer.onNext()
        observer.onCompleted()
      }
      return Disposables.create()
    }
  }
  
}
