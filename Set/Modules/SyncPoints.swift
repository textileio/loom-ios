import RealmSwift
import RxSwift
import Action

class SyncPoints {
  
  private let configuration: SetConfiguration
  private let realm: Realm
  private let apiClient: SetAPIClient
  private let reachabilityService: ReachabilityService

  private let disposeBag = DisposeBag()

  private let MinBatchSize = 48
  private let MinBatchSizeNoWifi = 48
  private let MaxBatchSize = 1000
  
  private lazy var syncPointsAction: Action<Void, Void> = Action(
    enabledIf: self.reachabilityService.reachability.map { $0.reachable },
    workFactory: { [unowned self] _ -> Observable<Void> in
      return self.syncPoints()
    }
  )
  
  init(configuration: SetConfiguration) {
    self.configuration = configuration
    self.realm = try! Realm(configuration: configuration.realmConfig)
    self.apiClient = configuration.provider.apiClient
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
