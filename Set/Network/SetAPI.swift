import Foundation

internal enum SetAPI {
  case registerClient(clientId: String, clientSecret: String, bundleId: String)
  case registerUser(clientId: String, userId: String)
  case createUser(clientId: String)
  case registerDeviceToken(clientId: String, userId: String, deviceToken: String)
  case refreshToken(expiredToken: String, refreshToken: String)
  case uploadContextEvents(clientId: String, userId: String, eventsJSON: [[String : Any]])
  case uploadStreamData(clientId: String, userId: String, dataJSON: [[String : Any]])
  case uploadPoints(clientId: String, userId: String, pointsJSON: [[String: Any]])
  case uploadWifi(clientId: String, userId: String, wifiJSON: [[String: Any]])
  case uploadActivities(clientId: String, userId: String, recordsJSON: [[String: Any]])
  case getContextHandlers(clientId: String, userId: String)
  case getPoints(clientId: String, userId: String, start: Date, stop: Date)
  case getWifi(clientId: String, userId: String, start: Date, stop: Date)
  case getActivities(clientId: String, userId: String, start: Date, stop: Date)
  case syncSketches(clientId: String, userId: String, actionsJSON: [[String: Any]])
}

extension SetAPI {

  var baseURL: URL {
    for bundle in Bundle.allBundles {
      if let url = bundle.object(forInfoDictionaryKey: "SetAPIUrl") as? String {
        return URL(string: url)!
      }
    }
    return URL(string: "https://api.set.gl")!
  }

  var path: String {
    switch self {
    case .registerClient:
      return "/applications/register"
    case .registerUser(let clientId, _), .createUser(let clientId):
      return "/applications/\(clientId)/users/register"
    case .registerDeviceToken(let clientId, let userId, _):
      return "/applications/\(clientId)/users/\(userId)/deviceToken"
    case .refreshToken:
      return "/auth/access_token"
    case .getContextHandlers(let clientId, let userId):
      return "/applications/\(clientId)/users/\(userId)/recipes"
    case .uploadContextEvents(let clientId, let userId, _):
      return "/applications/\(clientId)/users/\(userId)/recipes/events"
    case .uploadStreamData(let clientId, let userId, _):
      return "/applications/\(clientId)/users/\(userId)/streams"
    case .uploadPoints(let clientId, let userId, _), .getPoints(let clientId, let userId, _, _):
      return "/applications/\(clientId)/users/\(userId)/points"
    case .uploadWifi(let clientId, let userId, _), .getWifi(let clientId, let userId, _, _):
      return "/applications/\(clientId)/users/\(userId)/wifi"
    case .uploadActivities(let clientId, let userId, _), .getActivities(let clientId, let userId, _, _):
      return "/applications/\(clientId)/users/\(userId)/activities"
    case .syncSketches(let clientId, let userId, _):
      return "/applications/\(clientId)/users/\(userId)/sketches"
    }
  }

  var method: HTTPMethod {
    switch self {
    case .registerUser, .registerDeviceToken, .uploadContextEvents, .uploadStreamData, .uploadPoints, .uploadWifi, .uploadActivities:
      return .put
    case .registerClient, .createUser, .refreshToken, .syncSketches:
      return .post
    case .getContextHandlers, .getPoints, .getWifi, .getActivities:
      return .get
    }
  }

  var parameters: [String : Any]? {
    switch self {
    case .registerClient(let clientId, let clientSecret, let bundleId):
      return [
        "client_id": clientId,
        "client_secret": clientSecret,
        "bundle": bundleId
      ]
    case .registerUser(_, let userId):
      return [
        "id": userId
      ]
    case .createUser:
      return nil
    case .refreshToken(let expiredToken, let refreshToken):
      return [
        "access_token" : expiredToken,
        "refresh_token": refreshToken
      ]
    case .registerDeviceToken(_, _, let deviceToken):
      return [
        "deviceToken": deviceToken
      ]
    case .uploadContextEvents(_, _, let eventsJSON):
      return [
        "events": eventsJSON
      ]
    case .uploadStreamData(_, _, let dataJSON):
      return [
        "data": dataJSON
      ]
    case .uploadPoints(_, _, let pointsJSON):
      return [
        "features": pointsJSON,
        "type": "FeatureCollection"
      ]
    case .uploadWifi(_, _, let wifiJSON):
      return [
        "features": wifiJSON
      ]
    case .uploadActivities(_, _, let recordsJSON):
      return [
        "activities": recordsJSON
      ]
    case .getContextHandlers:
      return nil
    case .getPoints(_, _, let start, let stop):
      return [
        "start": Int(start.timeIntervalSince1970 * 1000),
        "stop": Int(stop.timeIntervalSince1970 * 1000)
      ]
    case .getWifi(_, _, let start, let stop):
      return [
        "start": Int(start.timeIntervalSince1970 * 1000),
        "stop": Int(stop.timeIntervalSince1970 * 1000)
      ]
    case .getActivities(_, _, let start, let stop):
      return [
        "start": Int(start.timeIntervalSince1970 * 1000),
        "stop": Int(stop.timeIntervalSince1970 * 1000)
      ]
    case .syncSketches(_, _, let actionsJSON):
      return [
        "actions": actionsJSON
      ]
    }
  }

  var sampleData: Data {
    switch self {
    case .registerClient, .registerUser, .createUser, .refreshToken:
      return futureExpiringTokenFromData(stubbedResponse("Token"))
    case .getContextHandlers:
      return "[]".utf8Encoded
//    case .getStreamData:
//      return "{\"gpsEvent\": [], \"wifiEvent\": [], \"activityRecord\": [], \"applicationState\": [], \"batteryState\": []]".utf8Encoded
    default:
      return "".utf8Encoded
    }
  }

  var tokenScope: TokenScope {
    switch self {
    case .registerClient:
      return .none
    case .registerUser, .createUser:
      return .client
    case .registerDeviceToken, .uploadContextEvents, .uploadStreamData, .uploadPoints, .uploadWifi, .getWifi, .getContextHandlers, .getPoints, .uploadActivities, .getActivities, .syncSketches:
      return .user
    default:
      return .none
    }
  }

  fileprivate func futureExpiringTokenFromData(_ data: Data) -> Data {
    var json = try! JSONSerialization.jsonObject(with: data, options: []) as! [String : Any]
    json["expires_at"] = Date(timeIntervalSinceNow: 60*60*24*7).timeIntervalSince1970
    json["refresh_expires_at"] = Date(timeIntervalSinceNow: 60*60*24*7).timeIntervalSince1970
    return try! JSONSerialization.data(withJSONObject: json, options: [])
  }
}

func stubbedResponse(_ filename: String) -> Data! {
  @objc class TestClass: NSObject { }
  
  let bundle = Bundle(for: TestClass.self)
  let path = bundle.path(forResource: filename, ofType: "json")
  return (try? Data(contentsOf: URL(fileURLWithPath: path!)))
}
