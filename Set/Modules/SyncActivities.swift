//import RealmSwift
//import UIKit
//
//internal final class SyncActivities: Updatable {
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
//  lazy private var syncActivitiesAction: Action<Void, Void> = Action(
//    workFactory: { [unowned self] _ -> Observable<Void> in
//      return self.syncActivities()
//    }
//  )
//
//  func update() {
//    syncActivitiesAction.execute(())
//  }
//
//  init(configuration: Configuration) {
//    self.configuration = configuration
//    self.realm = try! Realm(configuration: configuration.realmConfig)
//    self.apiClient = configuration.network.apiClient
//  }
//
//  private func syncActivities() -> Observable<Void> {
//    return Observable.just(realm.objects(RealmActivityRecord.self).filter("synced == false"))
//      .flatMap { [weak self] activities -> Observable<[RealmActivityRecord]> in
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
//        if willSync && !onBattery && !onWifi && activities.count < self.minBatchSizeNoBatteryNoWifi {
//          return Observable.empty()
//        } else if willSync && !onBattery && onWifi && activities.count < self.minBatchSizeNoBattery {
//          return Observable.empty()
//        } else if willSync && onBattery && !onWifi && activities.count < self.minBatchSizeNoWifi {
//          return Observable.empty()
//        } else if willSync && onBattery && onWifi && activities.count < self.minBatchSize {
//          return Observable.empty()
//        } else if !willSync && activities.count < self.minBatchSize {
//          // only ensures that on non-sync it behaves with minbatch
//          return Observable.empty()
//        } else {
//          // Get up to max activity and sync, calling recursively when done
//          guard activities.count > 0 else { return Observable.empty() }
//          let endCount = min(self.maxBatchSize, activities.count)
//          let activitiesToUpload = activities[0..<endCount]
//          let activitiesArray = Array(activitiesToUpload)
//          if willSync {
//            return self.apiClient.uploadActivities(activitiesArray)
//          } else {
//            return Observable.just(activitiesArray)
//          }
//        }
//      }
//      .flatMap { [unowned self] activities in
//        return self.markSynced(activities)
//      }
//      .flatMap { [unowned self] _ in
//        return self.cleanUp()
//      }
//      .flatMap { [unowned self] _ in
//        return self.syncActivities()
//      }
//  }
//
//  private func markSynced(_ activities: [RealmActivityRecord]) -> Observable<Void> {
//    return Observable.create { [weak self] observer in
//      do {
//        try self?.realm.safeWrite {
//          for activity in activities {
//            activity.synced = true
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
//      if let objects = self?.realm.objects(RealmActivityRecord.self)
//        .filter("synced == true AND onRoute = false") {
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
