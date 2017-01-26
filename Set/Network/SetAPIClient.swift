import Moya
import RxSwift

class SetAPIClient {
  
  lazy private var provider:RxMoyaProvider<SetAPI> = RxMoyaProvider(endpointClosure: SetAPI.endpointClosure, plugins: [AuthenticationHeaderPlugin(), NetworkLoggerPlugin(verbose: true)])
  
  func login(withAppToken appToken: String) -> Observable<Response> {
    return provider
      .request(.login(authorization: appToken))
      .filterSuccessfulStatusCodes()
  }

  func verify(withAppToken appToken: String, userId: String) -> Observable<Response> {
    return provider
      .request(.verify(userId: userId, token: appToken))
      .filterSuccessfulStatusCodes()
  }
  
//  lazy var syncPointsAction: Action<SetUser, Void> = Action(
//    enabledIf: self.reachabilityService.reachability.map { $0.reachable },
//    workFactory: { user -> Observable<Void> in
//      return self.syncPointsForUser(user)
//  }
//  )
//  
//  func syncPointsForUser(_ user: SetUser) -> Observable<Void> {
//    return Observable.just(try! Realm().objects(SetPoint.self))
//      .withLatestFrom(reachabilityService.reachability) { $0 }
//      .flatMap { points, reachabilityStatus -> Observable<[SetPoint]> in
//        switch reachabilityStatus {
//        case .unreachable:
//          return Observable.empty() // This could throw an error?
//        case .reachable(let viaWiFi):
//          if !viaWiFi && points.count < self.MIN_BATCH_SIZE_NO_WIFI {
//            return Observable.empty()
//          } else if viaWiFi && points.count < self.MIN_BATCH_SIZE {
//            return Observable.empty()
//          } else {
//            // Get up to max point and sync, calling recursively when done
//            guard points.count > 0 else { return Observable.empty() }
//            let endCount = min(self.MAX_BATCH_SIZE, points.count)
//            let pointsToUpload = points[0..<endCount]
//            let pointsArray = Array(pointsToUpload)
//            return self.uploadPoints(pointsArray, forUser: user)
//          }
//        }
//      }
//      .flatMap { points in
//        return  self.deleteObjects(points)
//      }
//      .flatMap { _ in
//        return self.syncPointsForUser(user)
//    }
//  }
//  
//  lazy var syncClustersAction: Action<SetUser, Void> = Action(
//    enabledIf: self.reachabilityService.reachability.map { $0.reachable },
//    workFactory: { user -> Observable<Void> in
//      return self.syncClustersForUser(user)
//  }
//  )
//  
//  func syncClustersForUser(_ user: SetUser) -> Observable<Void> {
//    return Observable.just(try! Realm().objects(ClusterResult.self))
//      .withLatestFrom(reachabilityService.reachability) { $0 }
//      .flatMap { clusters, reachabilityStatus -> Observable<[ClusterResult]> in
//        switch reachabilityStatus {
//        case .unreachable:
//          return Observable.empty() // This could throw an error?
//        case .reachable(let viaWiFi):
//          if !viaWiFi && clusters.count < self.MIN_CLUSTER_BATCH_SIZE_NO_WIFI {
//            return Observable.empty()
//          } else if viaWiFi && clusters.count < self.MIN_CLUSTER_BATCH_SIZE {
//            return Observable.empty()
//          } else {
//            // Get up to max point and sync, calling recursively when done
//            guard clusters.count > 0 else { return Observable.empty() }
//            let endCount = min(self.MAX_BATCH_SIZE, clusters.count)
//            let clustersToUpload = clusters[0..<endCount]
//            let clustersArray = Array(clustersToUpload)
//            return self.uploadClusters(clustersArray, forUser: user)
//          }
//        }
//      }
//      .flatMap { clusters in
//        return  self.deleteObjects(clusters)
//      }
//      .flatMap { _ in
//        return self.syncClustersForUser(user)
//    }
//  }
//  
//  private func deleteObjects(_ objects: [Object]) -> Observable<Void> {
//    return Observable.create({ observer -> Disposable in
//      do {
//        let realm = try Realm()
//        try realm.write {
//          realm.delete(objects)
//          observer.onNext()
//          observer.onCompleted()
//        }
//      } catch {
//        observer.onError(error)
//      }
//      return Disposables.create()
//    })
//  }
//  
//  // MARK: Private methods
//  
//  private func uploadPoints(_ points: [SetPoint], forUser user: SetUser) -> Observable<[SetPoint]> {
//    guard let userId = user.id else { return Observable.error(SetError.runtimeError) }
//    
//    let pointsJSON = points.map { $0.toJSON(withUserId: userId) }
//    
//    return provider.request(.uploadPoints(userId: userId, pointsJSON: pointsJSON))
//      .filterSuccessfulStatusCodes()
//      .map { _ in return points }
//      .catchError { error -> Observable<[SetPoint]> in
//        if case Moya.Error.statusCode(let response) = error, response.statusCode == 409 {
//          // The data already exists on the server
//          return Observable.just(points)
//        } else {
//          throw error
//        }
//    }
//  }
//  
//  private func uploadClusters(_ clusters: [ClusterResult], forUser user: SetUser) -> Observable<[ClusterResult]> {
//    guard let userId = user.id else { return Observable.error(SetError.runtimeError) }
//    
//    let clustersJSON = clusters
//      .filter { $0.count > 0 && $0.neighDist < DBL_MAX }
//      .map { $0.toJSON(withUserId: userId) }
//    
//    return provider.request(.uploadPoints(userId: userId, pointsJSON: clustersJSON))
//      .filterSuccessfulStatusCodes()
//      .map { _ in return clusters }
//      .catchError { error -> Observable<[ClusterResult]> in
//        if case Moya.Error.statusCode(let response) = error, response.statusCode == 409 {
//          // The data already exists on the server
//          return Observable.just(clusters)
//        } else {
//          throw error
//        }
//    }
//  }
  
  fileprivate init() {
    
  }
  
}

extension SetAPIClient {
  static let instance = SetAPIClient()
}
