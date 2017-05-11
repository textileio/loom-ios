import Moya
import RxSwift
import SwiftyJSON
import CoreLocation

class SetAPIClient {
  
  let configuration: SetConfiguration
  
  func registerClient() -> Observable<Token> {
    guard let bundleId = configuration.bundleId else { return Observable.error(SetError.missingBundleId) }
    return configuration.provider.request(.registerClient(clientId: configuration.clientId, clientSecret: configuration.clientSecret, bundleId: bundleId))
      .filterSuccessfulStatusCodes()
      .toToken()
      .do(onNext: { token in
        TokenData.instance.set(token: token, forScope: .client)
      })
  }
  
  func registerUser() -> Observable<Token> {
    return configuration.provider.request(.registerUser(clientId: configuration.clientId, userId: configuration.userId))
      .filterSuccessfulStatusCodes()
      .toToken()
      .do(onNext: { token in
        TokenData.instance.set(token: token, forScope: .user)
      })
  }
  
  func createUser() -> Observable<Token> {
    return configuration.provider.request(.createUser(clientId: configuration.clientId))
      .filterSuccessfulStatusCodes()
      .toToken()
      .do(onNext: { token in
        TokenData.instance.set(token: token, forScope: .user)
      })
  }
  
  func refreshToken(_ token: Token, forScope scope: TokenScope) -> Observable<Token> {
    return configuration.provider.request(.refreshToken(expiredToken: token.accessToken, refreshToken: token.refreshToken))
      .filterSuccessfulStatusCodes()
      .toToken()
      .do(onNext: { token in
        TokenData.instance.set(token: token, forScope: scope)
      })
  }

  func uploadPoints(_ points: [RealmPoint]) -> Observable<[RealmPoint]> {
    let pointsJSON = points.map { $0.toJSON() }
    return configuration.provider.request(.uploadPoints(clientId: configuration.clientId, userId: configuration.userId, pointsJSON: pointsJSON))
      .filterSuccessfulStatusCodes()
      .map { _ in return points }
      .catchError { error -> Observable<[RealmPoint]> in
        if case Moya.MoyaError.statusCode(let response) = error, response.statusCode == 409 {
          // The data already exists on the server
          return Observable.just(points)
        } else {
          throw error
        }
      }
  }

  func syncSketches(_ actions: [SyncAction]) -> Observable<[SyncAction]> {
    let actionsJSON = actions.map { $0.toJSON() }
    return configuration.provider.request(.syncSketches(clientId: configuration.clientId, userId: configuration.userId, actionsJSON: actionsJSON))
      .filterSuccessfulStatusCodes()
      .map { _ in return actions }
      .catchError { error -> Observable<[SyncAction]> in
        throw error
    }
  }

  func getSyncedPoints(start: Date, stop: Date) -> Observable<[SetPoint]> {
    return configuration.provider.request(.getPoints(clientId: configuration.clientId, userId: configuration.userId, start: start, stop: stop))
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
              let horizontalAccuracy = json["properties"]["horizontal_accuracy"].double,
              let verticalAccuracy = json["properties"]["vertical_accuracy"].double,
              let course = json["properties"]["course"].double,
              let speed = json["properties"]["speed"].double,
              let altitude = json["properties"]["altitude"].double,
              let date = Date.Formatter.iso8601.date(from: timestamp)
              else { return nil }

            let coordinate = CLLocationCoordinate2D(latitude: latitude, longitude: longitude)
            let location = CLLocation(coordinate: coordinate, altitude: altitude, horizontalAccuracy: horizontalAccuracy, verticalAccuracy: verticalAccuracy, course: course, speed: speed, timestamp: date)

            return SetPoint(location: location, activityType: activityType)
          }
          .flatMap { $0 }

        return points ?? []
      }
  }

  init(configuration: SetConfiguration) {
    self.configuration = configuration
    self.configuration.provider.apiClient = self
  }
  
}

extension ObservableType where Self.E == Moya.Response {
  func toToken() -> Observable<Token> {
    return self
      .mapJSON()
      .map { JSON($0) }
      .map { json -> Token in
        guard
          let accessToken = json["access_token"].string,
          let expiresAt = json["expires_at"].double,
          let refreshToken = json["refresh_token"].string,
          let refreshExpiresAt = json["refresh_expires_at"].double,
          let subjectId = json["subject_id"].string
          else {
            throw SetError.jsonDecodingError
        }
        let token = Token()
        token.accessToken = accessToken
        token.accessTokenExpiration = Date(timeIntervalSince1970: expiresAt)
        token.refreshToken = refreshToken
        token.refreshTokenExpiration = Date(timeIntervalSince1970: refreshExpiresAt)
        token.subjectId = subjectId
        return token
      }
  }
}
