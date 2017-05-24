import Moya
import RxSwift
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
      .map { json -> [SetPoint] in
        guard let dict = json as? [String: Any],
          let featuresArray = dict["features"] as? [Any]
        else { return [] }
        return featuresArray
          .map { feature -> SetPoint? in
            guard let coordinates = ((feature as? [String : Any])?["geometry"] as? [String : Any])?["coordinates"] as? [Double],
              let properties = ((feature as? [String : Any])?["properties"] as? [String : Any]),
              let timestamp = properties["timestamp"] as? Double,
              let activityTypeRawValue = properties["activity_type"] as? Int,
              let activityType = SetActivityType(rawValue: activityTypeRawValue),
              let horizontalAccuracy = properties["horizontal_accuracy"] as? Double,
              let verticalAccuracy = properties["vertical_accuracy"] as? Double,
              let course = properties["course"] as? Double,
              let speed = properties["speed"] as? Double,
              let altitude = properties["altitude"] as? Double
              else { return nil }

            let longitude = coordinates[0]
            let latitude = coordinates[1]

            let date = Date(timeIntervalSince1970: timestamp / 1000.0)
            let coordinate = CLLocationCoordinate2D(latitude: latitude, longitude: longitude)
            let location = CLLocation(coordinate: coordinate, altitude: altitude, horizontalAccuracy: horizontalAccuracy, verticalAccuracy: verticalAccuracy, course: course, speed: speed, timestamp: date)

            return SetPoint(location: location, activityType: activityType)
          }
          .flatMap { $0 }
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
      .map { json -> Token in
        guard let dict = json as? [String : Any],
          let accessToken = dict["access_token"] as? String,
          let expiresAt = dict["expires_at"] as? Double,
          let refreshToken = dict["refresh_token"] as? String,
          let refreshExpiresAt = dict["refresh_expires_at"] as? Double,
          let subjectId = dict["subject_id"] as? String
        else { throw SetError.jsonDecodingError }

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
