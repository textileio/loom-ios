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
    let pointsJSON = points.map { $0.toJSON() }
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

  func syncTransitionLogs(_ actions: [RealmSyncAction], forUserId userId: String) -> Observable<[RealmSyncAction]> {
    let actionsJSON = actions.map { $0.toJSON() }
    return provider.request(.syncTransitionLogs(userId: userId, actionsJSON: actionsJSON))
      .filterSuccessfulStatusCodes()
      .map { _ in return actions }
      .catchError { error -> Observable<[RealmSyncAction]> in
        throw error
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
              let timestamp = json["properties"]["timestamp"].string,
              let activityTypeRawValue = json["properties"]["activity_type"].int,
              let activityType = SetActivityType(rawValue: activityTypeRawValue),
              let date = Date.Formatter.iso8601.date(from: timestamp)
              else { return nil }

            let coordinate = CLLocationCoordinate2D(latitude: latitude, longitude: longitude)
            let location = CLLocation(coordinate: coordinate, altitude: 0, horizontalAccuracy: 0, verticalAccuracy: 0, course: 0, speed: 0, timestamp: date)

            return SetPoint(location: location, activityType: activityType)
          }
          .flatMap { $0 }

        return points ?? []
      }
  }
  
  fileprivate init() {

  }
  
}

extension SetAPIClient {
  static let instance = SetAPIClient()
}
