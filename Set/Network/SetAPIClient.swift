import Moya
import RxSwift
import SwiftyJSON
import CoreLocation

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
  
  func uploadPoints(_ points: [RealmPoint], forUserId userId: String) -> Observable<[RealmPoint]> {
    let pointsJSON = points.map { $0.toJSON(withUserId: userId) }
    return provider.request(.uploadPoints(userId: userId, pointsJSON: pointsJSON))
      .filterSuccessfulStatusCodes()
      .map { _ in return points }
      .catchError { error -> Observable<[RealmPoint]> in
        if case Moya.Error.statusCode(let response) = error, response.statusCode == 409 {
          // The data already exists on the server
          return Observable.just(points)
        } else {
          throw error
        }
      }
  }
  
  func getSyncedPoints(forUserId userId: String, start: Date, stop: Date) -> Observable<[SetPoint]> {
    return provider.request(.getPoints(userId: userId, start: start, stop: stop))
      .filterSuccessfulStatusCodes()
      .mapJSON()
      .map { jsonData in
        return JSON(jsonData)
      }
      .map { json -> [SetPoint] in
        let dateFormatter = DateFormatter()
        dateFormatter.dateFormat =  "yyyy-MM-dd'T'HH:mm:ss.SSSX"
        let points = json["features"].array?
          .map { json -> SetPoint? in
            guard let longitude = json["geometry"]["coordinates"][0].double,
              let latitude = json["geometry"]["coordinates"][1].double,
              let accuracy = json["properties"]["accuracy"].double,
              let speed = json["properties"]["speed"].double,
              let timestamp = json["properties"]["timestamp"].string,
              let motionType = json["properties"]["motion_type"].int,
              let activityType = SetActivityType(rawValue: motionType),
//              let date = dateFormatter.date(from: timestamp)
              let date = Date.Formatter.iso8601.date(from: timestamp)
              else { return nil }
            
            let coordinate = CLLocationCoordinate2D(latitude: latitude, longitude: longitude)
            let location = CLLocation(coordinate: coordinate, altitude: 0, horizontalAccuracy: accuracy, verticalAccuracy: 0, course: 0, speed: speed, timestamp: date)
            
            return SetPoint(location: location, activityType: activityType)
          }
          .flatMap { $0 }
        
        return points ?? []
      }
  }

  func geocodeVenues(withLongitude longitude: Double, withLatitude latitude: Double, forUserId userId: String) -> Observable<Response> {
    print("GEOCODING")
    return provider.request(.geocodeVenues(userId: userId, longitude: longitude, latitude: latitude))
      .filterSuccessfulStatusCodes()
//      .map { _ in return points }
//    for venue in venues {
//      print(venue)
//    }
  }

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
//
//  // MARK: Private methods
//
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
