import RealmSwift
import RxSwift
import UIKit
import UserNotifications

class SyncPoints {
  
  private let configuration: SetConfiguration
  private let realm: Realm
  private let apiClient: SetAPIClient
  private let reachabilityService: ReachabilityService

  private let disposeBag = DisposeBag()

  private let MinBatchSize = 50
  private let MinBatchSizeNoBattery = 1000
  private let MinBatchSizeNoWifi = 1500
  private let MinBatchSizeNoBatteryNoWifi = 2000
  private let MaxBatchSize = 100
  
  private lazy var syncPointsAction: Action<Void, Void> = Action(
    enabledIf: self.reachabilityService.reachability.map { $0.reachable },
    workFactory: { [unowned self] _ -> Observable<Void> in
      return self.syncPoints()
    }
  )
  
  init(configuration: SetConfiguration) {
    self.configuration = configuration
    self.realm = try! Realm(configuration: configuration.realmConfig)
    self.apiClient = configuration.network.apiClient
    reachabilityService = try! DefaultReachabilityService()
    
    let points = realm.objects(RealmPoint.self)
    Observable.of(collection: points)
      .subscribe(onNext: { [weak self]  _ in
        self?.syncPointsAction.execute()
      })
      .addDisposableTo(disposeBag)
  }
  
  private func syncPoints() -> Observable<Void> {
    return Observable.just(realm.objects(RealmPoint.self))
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
          // set battery monitoring back to original state
          if !onBattery && !viaWiFi && points.count < self.MinBatchSizeNoBatteryNoWifi {
            return Observable.empty()
          } else if !onBattery && viaWiFi && points.count < self.MinBatchSizeNoBattery {
            return Observable.empty()
          } else if onBattery && !viaWiFi && points.count < self.MinBatchSizeNoWifi {
            return Observable.empty()
          } else if onBattery && viaWiFi && points.count < self.MinBatchSize {
            return Observable.empty()
          } else {
            let content = UNMutableNotificationContent()
            content.body = "Uploading points: " + String(points.count)
            let request = UNNotificationRequest(identifier: "points", content: content, trigger: nil)
            let center = UNUserNotificationCenter.current()
            center.add(request)
            // Get up to max point and sync, calling recursively when done
            guard points.count > 0 else { return Observable.empty() }
            let endCount = min(self.MaxBatchSize, points.count)
            let pointsToUpload = points[0..<endCount]
            let pointsArray = Array(pointsToUpload)
            if self.configuration.syncToServer {
              return self.apiClient.uploadPoints(pointsArray)
            } else {
              return Observable.just(pointsArray)
            }
          }
        }
      }
      .flatMap { [unowned self] points in
        return self.deleteObjects(points)
      }
      .flatMap { [unowned self] _ in
        return self.syncPoints()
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
