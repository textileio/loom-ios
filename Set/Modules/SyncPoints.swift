import RealmSwift
import RxSwift
import RxRealm
import Action

class SyncPoints {
  
  let realm: Realm
  let userId: String
  
  let disposeBag = DisposeBag()
  
  private let MIN_BATCH_SIZE = 120
  private let MIN_BATCH_SIZE_NO_WIFI = 120
  private let MAX_BATCH_SIZE = 12000
  
  private let reachabilityService: ReachabilityService
  private let apiClient = SetAPIClient.instance
  
  private lazy var syncPointsAction: Action<Void, Void> = Action(
    enabledIf: self.reachabilityService.reachability.map { $0.reachable },
    workFactory: { _ -> Observable<Void> in
      return self.syncPoints()
    }
  )
  
  init(realm: Realm, userId: String) {
    self.realm = realm
    self.userId = userId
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
          if !viaWiFi && points.count < self.MIN_BATCH_SIZE_NO_WIFI {
            return Observable.empty()
          } else if viaWiFi && points.count < self.MIN_BATCH_SIZE {
            return Observable.empty()
          } else {
            // Get up to max point and sync, calling recursively when done
            guard points.count > 0 else { return Observable.empty() }
            let endCount = min(self.MAX_BATCH_SIZE, points.count)
            let pointsToUpload = points[0..<endCount]
            let pointsArray = Array(pointsToUpload)
            return self.apiClient.uploadPoints(pointsArray, forClientId: "asdf", andUserId: self.userId)
          }
        }
      }
      .flatMap { points in
        return  self.deleteObjects(points)
      }
      .flatMap { _ in
        return self.syncPoints()
      }
  }
  
  private func deleteObjects(_ objects: [Object]) -> Observable<Void> {
    return Observable.create { [weak self] observer in
      do {
        try self?.realm.write {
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
