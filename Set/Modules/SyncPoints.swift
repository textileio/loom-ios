import RealmSwift
import RxSwift
import RxRealm
import Action

class SyncPoints {
  
  private let realm: Realm
  private let apiClient: SetAPIClient
  private let reachabilityService: ReachabilityService

  private let disposeBag = DisposeBag()

  private let MinBatchSize = 48
  private let MinBatchSizeNoWifi = 48
  private let MaxBatchSize = 10000
  
  private lazy var syncPointsAction: Action<Void, Void> = Action(
    enabledIf: self.reachabilityService.reachability.map { $0.reachable },
    workFactory: { _ -> Observable<Void> in
      return self.syncPoints()
    }
  )
  
  init(realm: Realm, apiClient: SetAPIClient) {
    self.realm = realm
    self.apiClient = apiClient
    reachabilityService = try! DefaultReachabilityService()
    
    let points = realm.objects(RealmPoint.self)
    Observable.collection(from: points)
      .subscribe(onNext: { [weak self]  _ in
        self?.syncPointsAction.execute()
      })
      .addDisposableTo(disposeBag)
  }
  
  private func syncPoints() -> Observable<Void> {
    return Observable.just(realm.objects(RealmPoint.self))
      .withLatestFrom(reachabilityService.reachability) { $0 }
      .flatMap { points, reachabilityStatus -> Observable<[RealmPoint]> in
        switch reachabilityStatus {
        case .unreachable:
          return Observable.empty() // This could throw an error?
        case .reachable(let viaWiFi):
          if !viaWiFi && points.count < self.MinBatchSizeNoWifi {
            return Observable.empty()
          } else if viaWiFi && points.count < self.MinBatchSize {
            return Observable.empty()
          } else {
            // Get up to max point and sync, calling recursively when done
            guard points.count > 0 else { return Observable.empty() }
            let endCount = min(self.MaxBatchSize, points.count)
            let pointsToUpload = points[0..<endCount]
            let pointsArray = Array(pointsToUpload)
            return self.apiClient.uploadPoints(pointsArray)
          }
        }
      }
      .flatMap { points in
        return self.deleteObjects(points)
      }
      .flatMap { _ in
        return self.syncPoints()
      }
  }
  
  private func deleteObjects(_ objects: [Object]) -> Observable<Void> {
    return Observable.create { [weak self] observer in
      DispatchQueue.main.async {
        do {
          try self?.realm.write {
            self?.realm.delete(objects)
            observer.onNext()
            observer.onCompleted()
          }
        } catch {
          observer.onError(error)
        }
      }
      return Disposables.create()
    }
  }
}
