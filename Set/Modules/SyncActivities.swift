import RealmSwift
import RxSwift
import UIKit

class SyncActivities {
  
  private let configuration: Configuration
  private let realm: Realm
  private let apiClient: SetAPIClient
  private let reachabilityService: ReachabilityService

  private let disposeBag = DisposeBag()

  private let MinBatchSize = 50
  private let MinBatchSizeNoBattery = 4000
  private let MinBatchSizeNoWifi = 6000
  private let MinBatchSizeNoBatteryNoWifi = 8000
  private let MaxBatchSize = 100
  
  private lazy var syncActivitiesAction: Action<Void, Void> = Action(
    enabledIf: self.reachabilityService.reachability.map { $0.reachable },
    workFactory: { [unowned self] _ -> Observable<Void> in
      return self.syncActivities()
    }
  )
  
  init(configuration: Configuration) {
    self.configuration = configuration
    self.realm = try! Realm(configuration: configuration.realmConfig)
    self.apiClient = configuration.network.apiClient
    reachabilityService = try! DefaultReachabilityService()
    
    let activities = realm.objects(RealmActivityRecord.self).filter("synced == false")
    Observable.of(collection: activities)
      .subscribe(onNext: { [weak self]  _ in
        self?.syncActivitiesAction.execute()
      })
      .addDisposableTo(disposeBag)
  }
  
  private func syncActivities() -> Observable<Void> {
    return Observable.just(realm.objects(RealmActivityRecord.self).filter("synced == false"))
      .withLatestFrom(reachabilityService.reachability) { $0 }
      .flatMap { [weak self] activities, reachabilityStatus -> Observable<[RealmActivityRecord]> in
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
          if willSync && !onBattery && !viaWiFi && activities.count < self.MinBatchSizeNoBatteryNoWifi {
            return Observable.empty()
          } else if willSync && !onBattery && viaWiFi && activities.count < self.MinBatchSizeNoBattery {
            return Observable.empty()
          } else if willSync && onBattery && !viaWiFi && activities.count < self.MinBatchSizeNoWifi {
            return Observable.empty()
          } else if willSync && onBattery && viaWiFi && activities.count < self.MinBatchSize {
            return Observable.empty()
          } else if !willSync && activities.count < self.MinBatchSize {
            // only ensures that on non-sync it behaves with minbatch
            return Observable.empty()
          } else {
            // Get up to max activity and sync, calling recursively when done
            guard activities.count > 0 else { return Observable.empty() }
            let endCount = min(self.MaxBatchSize, activities.count)
            let activitiesToUpload = activities[0..<endCount]
            let activitiesArray = Array(activitiesToUpload)
            if willSync {
              return self.apiClient.uploadActivities(activitiesArray)
            } else {
              return Observable.just(activitiesArray)
            }
          }
        }
      }
      .flatMap { [unowned self] activities in
        return self.markSynced(activities)
      }
      .flatMap { [unowned self] _ in
        return self.cleanUp()
      }
      .flatMap { [unowned self] _ in
        return self.syncActivities()
      }
  }

  private func markSynced(_ activities: [RealmActivityRecord]) -> Observable<Void> {
    return Observable.create { [weak self] observer in
      do {
        try self?.realm.safeWrite {
          for activity in activities {
            activity.synced = true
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
      if let objects = self?.realm.objects(RealmActivityRecord.self)
        .filter("synced == true AND onRoute = false") {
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
