import RealmSwift
import RxSwift
import UIKit

class SyncPoints {
  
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
  
  private lazy var syncPointsAction: Action<Void, Void> = Action(
    enabledIf: self.reachabilityService.reachability.map { $0.reachable },
    workFactory: { [unowned self] _ -> Observable<Void> in
      return self.syncPoints()
    }
  )
  
  init(configuration: Configuration) {
    self.configuration = configuration
    self.realm = try! Realm(configuration: configuration.realmConfig)
    self.apiClient = configuration.network.apiClient
    reachabilityService = try! DefaultReachabilityService()
    
    let points = realm.objects(RealmPoint.self).filter("synced == false")
    Observable.of(collection: points)
      .subscribe(onNext: { [weak self]  _ in
        self?.syncPointsAction.execute()
      })
      .addDisposableTo(disposeBag)
  }
  
  private func syncPoints() -> Observable<Void> {
    return Observable.just(realm.objects(RealmPoint.self).filter("synced == false"))
      .withLatestFrom(reachabilityService.reachability) { $0 }
      .flatMap { [weak self] points, reachabilityStatus -> Observable<[RealmPoint]> in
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
          if willSync && !onBattery && !viaWiFi && points.count < self.MinBatchSizeNoBatteryNoWifi {
            return Observable.empty()
          } else if willSync && !onBattery && viaWiFi && points.count < self.MinBatchSizeNoBattery {
            return Observable.empty()
          } else if willSync && onBattery && !viaWiFi && points.count < self.MinBatchSizeNoWifi {
            return Observable.empty()
          } else if willSync && onBattery && viaWiFi && points.count < self.MinBatchSize {
            return Observable.empty()
          } else if !willSync && points.count < self.MinBatchSize {
            // only ensures that on non-sync it behaves with minbatch
            return Observable.empty()
          } else {
            // Get up to max point and sync, calling recursively when done
            guard points.count > 0 else { return Observable.empty() }
            let endCount = min(self.MaxBatchSize, points.count)
            let pointsToUpload = points[0..<endCount]
            let pointsArray = Array(pointsToUpload)
            if willSync {
              return self.apiClient.uploadPoints(pointsArray)
            } else {
              return Observable.just(pointsArray)
            }
          }
        }
      }
      .flatMap { [unowned self] points in
        return self.markSynced(points)
      }
      .flatMap { [unowned self] _ in
        return self.cleanUp()
      }
      .flatMap { [unowned self] _ in
        return self.syncPoints()
      }
  }

  private func markSynced(_ points: [RealmPoint]) -> Observable<Void> {
    return Observable.create { [weak self] observer in
      do {
        try self?.realm.safeWrite {
          for point in points {
            point.synced = true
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
      if let objects = self?.realm.objects(RealmPoint.self)
        .filter("synced == true AND onRoute = false AND inSummary = false") {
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
