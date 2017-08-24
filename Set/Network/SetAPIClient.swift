import RxSwift
import CoreLocation
import CoreMotion

class SetAPIClient {
  
  let configuration: Configuration
  
  func registerClient() -> Observable<Token> {
    guard let bundleId = configuration.bundleId else { return Observable.error(SetError.missingBundleId) }
    return configuration.network.request(.registerClient(clientId: configuration.clientId, clientSecret: configuration.clientSecret, bundleId: bundleId))
      .filterSuccessfulStatusCodes()
      .toToken()
      .do(onNext: { token in
        TokenData.instance.set(token: token, forScope: .client)
      })
  }
  
  func registerUser() -> Observable<Token> {
    return configuration.network.request(.registerUser(clientId: configuration.clientId, userId: configuration.userId))
      .filterSuccessfulStatusCodes()
      .toToken()
      .do(onNext: { token in
        TokenData.instance.set(token: token, forScope: .user)
      })
  }
  
  func createUser() -> Observable<Token> {
    return configuration.network.request(.createUser(clientId: configuration.clientId))
      .filterSuccessfulStatusCodes()
      .toToken()
      .do(onNext: { token in
        TokenData.instance.set(token: token, forScope: .user)
      })
  }

  func touchUser() -> Observable<Void> {
    return configuration.network.request(.touchUser(clientId: configuration.clientId, userId: configuration.userId))
      .filterSuccessfulStatusCodes()
      .map { _ in return }
  }

  func registerDeviceToken(_ deviceToken: String) -> Observable<Void> {
    return configuration.network.request(.registerDeviceToken(clientId: configuration.clientId, userId: configuration.userId, deviceToken: deviceToken))
      .filterSuccessfulStatusCodes()
      .map { _ in return }
  }
  
  func refreshToken(_ token: Token, forScope scope: TokenScope) -> Observable<Token> {
    return configuration.network.request(.refreshToken(expiredToken: token.accessToken, refreshToken: token.refreshToken))
      .filterSuccessfulStatusCodes()
      .toToken()
      .do(onNext: { token in
        TokenData.instance.set(token: token, forScope: scope)
      })
  }

  func uploadContextEvents(events: [RealmContextEvent]) -> Observable<[RealmContextEvent]> {
    let eventsJSON = events.map { $0.toJSON() }
    return configuration.network.request(.uploadContextEvents(clientId: configuration.clientId, userId: configuration.userId, eventsJSON: eventsJSON))
      .filterSuccessfulStatusCodes()
      .map { _ in return events }
      .catchError { error -> Observable<[RealmContextEvent]> in
        // Returned events will be deleted, so return empty and try again next time
        return Observable.just([])
      }
  }

  func uploadPoints(_ points: [RealmPoint]) -> Observable<[RealmPoint]> {
    let pointsJSON = points.map { $0.toJSON() }
    return configuration.network.request(.uploadPoints(clientId: configuration.clientId, userId: configuration.userId, pointsJSON: pointsJSON))
      .filterSuccessfulStatusCodes()
      .map { _ in return points }
      .catchError { error -> Observable<[RealmPoint]> in
        if case NetworkError.statusCode(let response, _) = error, response.statusCode == 409 {
          // The data already exists on the server
          return Observable.just(points)
        } else {
          throw error
        }
      }
  }

  func uploadWifi(_ wifi: [RealmWifiVisitsEvent]) -> Observable<[RealmWifiVisitsEvent]> {
    let wifiJSON = wifi.map { $0.toJSON() }
    return configuration.network.request(.uploadWifi(clientId: configuration.clientId, userId: configuration.userId, wifiJSON: wifiJSON))
      .filterSuccessfulStatusCodes()
      .map { _ in return wifi }
      .catchError { error -> Observable<[RealmWifiVisitsEvent]> in
        if case NetworkError.statusCode(let response, _) = error, response.statusCode == 409 {
          // The data already exists on the server
          return Observable.just(wifi)
        } else {
          throw error
        }
    }
  }

  func uploadActivities(_ records: [RealmActivityRecord]) -> Observable<[RealmActivityRecord]> {
    let recordsJSON = records.map { $0.toJSON() }
    return configuration.network.request(.uploadActivities(clientId: configuration.clientId, userId: configuration.userId, recordsJSON: recordsJSON))
      .filterSuccessfulStatusCodes()
      .map { _ in return records }
      .catchError { error -> Observable<[RealmActivityRecord]> in
        if case NetworkError.statusCode(let response, _) = error, response.statusCode == 409 {
          // The data already exists on the server
          return Observable.just(records)
        } else {
          throw error
        }
      }
  }

  func syncSketches(_ actions: [SyncAction]) -> Observable<[SyncAction]> {
    let actionsJSON = actions.map { $0.toJSON() }
    return configuration.network.request(.syncSketches(clientId: configuration.clientId, userId: configuration.userId, actionsJSON: actionsJSON))
      .filterSuccessfulStatusCodes()
      .map { _ in return actions }
  }

  func getRecipes() -> Observable<[ContextHandler]> {
    return configuration.network.request(.getRecipes(clientId: configuration.clientId, userId: configuration.userId))
      .filterSuccessfulStatusCodes()
      .mapJSON()
      .map { json -> [ContextHandler] in
        guard let recipes = json as? [Any] else { return [] }
        return recipes
          .map { recipe -> ContextHandler? in
            guard let json = recipe as? [String : Any] else { return nil }
            return ContextHandler(json: json)
          }
          .flatMap { $0 }
      }
  }

  func getSyncedPoints(start: Date, stop: Date) -> Observable<[Point]> {
    return configuration.network.request(.getPoints(clientId: configuration.clientId, userId: configuration.userId, start: start, stop: stop))
      .filterSuccessfulStatusCodes()
      .mapJSON()
      .map { json -> [Point] in
        guard let dict = json as? [String: Any],
          let featuresArray = dict["features"] as? [Any]
        else { return [] }
        return featuresArray.flatMap { feature -> Point? in
          guard let coordinates = ((feature as? [String : Any])?["geometry"] as? [String : Any])?["coordinates"] as? [Double],
                let properties = ((feature as? [String : Any])?["properties"] as? [String : Any]),
                let id = properties["id"] as? String,
                let typeString = properties["type"] as? String,
                let timestamp = (properties["timestamp"] as? Double).flatMap({ Date(millisecondsSince1970: $0) }),
                let horizontalAccuracy = properties["horizontal_accuracy"] as? Double,
                let verticalAccuracy = properties["vertical_accuracy"] as? Double,
                let course = properties["course"] as? Double,
                let speed = properties["speed"] as? Double,
                let altitude = properties["altitude"] as? Double
            else { return nil }

          let type: PointType = PointType(rawValue: typeString) ?? .unknown
          let longitude = coordinates[0]
          let latitude = coordinates[1]
          let recordTime = (properties["recordTime"] as? Double).flatMap({ Date(millisecondsSince1970: $0) }) ?? timestamp
          let timestamp2 = (properties["timestamp2"] as? Double).flatMap { Date(millisecondsSince1970: $0) }
          let coordinate = CLLocationCoordinate2D(latitude: latitude, longitude: longitude)
          let location = CLLocation(coordinate: coordinate,
                                    altitude: altitude,
                                    horizontalAccuracy: horizontalAccuracy,
                                    verticalAccuracy: verticalAccuracy,
                                    course: course,
                                    speed: speed,
                                    timestamp: timestamp)
          return Point(id: id, recordTime: recordTime, type: type, location: location, secondaryTimestamp: timestamp2)
        }
      }
  }

  func getSyncedWifiVisits(start: Date, stop: Date) -> Observable<[WifiVisitsEvent]> {
    return configuration.network.request(.getWifi(clientId: configuration.clientId, userId: configuration.userId, start: start, stop: stop))
      .filterSuccessfulStatusCodes()
      .mapJSON()
      .map { json -> [WifiVisitsEvent] in
        guard let dict = json as? [String: Any],
          let featuresArray = dict["features"] as? [Any]
        else { return [] }
        return featuresArray.flatMap { feature -> WifiVisitsEvent? in
          guard let data = feature as? [String : Any],
            let bssid = data["bssid"] as? String,
            let ssid = data["ssid"] as? String,
            let timestamp = (data["timestamp"] as? Double).flatMap({ Date(millisecondsSince1970: $0) }),
            let event = data["event"] as? String
          else { return nil }
          let action: VisitsAction
          switch event {
          case VisitsAction.arriveValue:
            action = .arrive(time: timestamp)
          case VisitsAction.departValue:
            let secondaryTimestamp = (data["secondaryTimestamp"] as? Double).flatMap { Date(millisecondsSince1970: $0) }
            action = .depart(arrivalTime: secondaryTimestamp, departureTime: timestamp)
          default:
            return nil
          }
          return WifiVisitsEvent(action: action, bssid: bssid, ssid: ssid)
        }
      }
  }

  func getSyncedActivities(start: Date, stop: Date) -> Observable<[ActivityRecord]> {
    return configuration.network.request(.getActivities(clientId: configuration.clientId, userId: configuration.userId, start: start, stop: stop))
      .filterSuccessfulStatusCodes()
      .mapJSON()
      .map { json -> [ActivityRecord] in
        guard let dict = json as? [String: Any],
              let activitiesArray = dict["activities"] as? [Any]
          else { return [] }
        return activitiesArray
          .map { activity -> ActivityRecord? in
            guard let record = activity as? [String : Any],
                  let id = record["id"] as? String,
                  let timestampMilliseconds = record["timestamp"] as? Double,
                  let stationary = record["stationary"] as? Bool,
                  let walking = record["walking"] as? Bool,
                  let running = record["running"] as? Bool,
                  let automotive = record["automotive"] as? Bool,
                  let cycling = record["cycling"] as? Bool,
                  let unknown = record["unknown"] as? Bool,
                  let confidenceInt = record["confidence"] as? Int
              else { return nil }

            let confidence = CMMotionActivityConfidence(rawValue: confidenceInt)!
            let timestamp = Date(millisecondsSince1970: timestampMilliseconds)
            return ActivityRecord(id: id,
                                  stationary: stationary,
                                  walking: walking,
                                  running: running,
                                  automotive: automotive,
                                  cycling: cycling,
                                  unknown: unknown,
                                  timestamp: timestamp,
                                  confidence: confidence)
          }
          .flatMap { $0 }
      }
  }

  init(configuration: Configuration) {
    self.configuration = configuration
    self.configuration.network.apiClient = self
  }
  
}
