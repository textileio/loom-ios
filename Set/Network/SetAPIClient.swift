import Moya
import RxSwift
import SwiftyJSON
import CoreLocation

class SetAPIClient {
  
  lazy private var provider: AuthenticatedProvider = AuthenticatedProvider(endpointClosure: SetAPI.endpointClosure, plugins: [AuthenticationHeaderPlugin(), NetworkLoggerPlugin(verbose: true)])
  
  func uploadPoints(_ points: [RealmPoint], forClientId clientId: String, andUserId userId: String) -> Observable<[RealmPoint]> {
    let pointsJSON = points.map { $0.toJSON() }
    return provider.request(.uploadPoints(clientId: clientId, userId: userId, pointsJSON: pointsJSON))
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
  
  func getSyncedPoints(forClientId clientId: String, andUserId userId: String, start: Date, stop: Date) -> Observable<[SetPoint]> {
    return provider.request(.getPoints(clientId: clientId, userId: userId, start: start, stop: stop))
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

  func geocodeVenues(withLongitude longitude: Double, withLatitude latitude: Double, forUserId userId: String) -> Observable<Response> {
    print("GEOCODING")
    return provider.request(.geocodeVenues(userId: userId, longitude: longitude, latitude: latitude))
      .filterSuccessfulStatusCodes()
  }
  
  fileprivate init() {
    
  }
  
}

extension SetAPIClient {
  static let instance = SetAPIClient()
}
