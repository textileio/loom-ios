import Foundation

internal enum SetAPI {
  case registerClient(clientId: String, clientSecret: String, bundleId: String)
  case registerUser(clientId: String, userId: String)
  case createUser(clientId: String)
  case updateUserInfo(clientId: String, userId: String, deviceToken: String?, userName: String?)
  case refreshToken(expiredToken: String, refreshToken: String)
  case getContextHandlers(clientId: String, userId: String)
  case uploadContextEvents(clientId: String, userId: String, eventsJSON: [[String : Any]])
  case getStreamData(clientId: String, userId: String, start: Date, stop: Date, types: [StreamType])
  case uploadStreamData(clientId: String, userId: String, dataJSON: [[String : Any]])
  case uploadSyncActions(clientId: String, userId: String, actionsJSON: [[String: Any]])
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
    case .updateUserInfo(let clientId, let userId, _, _):
      return "/applications/\(clientId)/users/\(userId)/userInfo"
    case .refreshToken:
      return "/auth/access_token"
    case .getContextHandlers(let clientId, let userId):
      return "/applications/\(clientId)/users/\(userId)/recipes"
    case .uploadContextEvents(let clientId, let userId, _):
      return "/applications/\(clientId)/users/\(userId)/recipes/events"
    case .getStreamData(let clientId, let userId, _, _, _):
      return "/applications/\(clientId)/users/\(userId)/streams"
    case .uploadStreamData(let clientId, let userId, _):
      return "/applications/\(clientId)/users/\(userId)/streams"
    case .uploadSyncActions(let clientId, let userId, _):
      return "/applications/\(clientId)/users/\(userId)/sketches"
    }
  }

  var method: HTTPMethod {
    switch self {
    case .registerUser, .updateUserInfo, .uploadContextEvents, .uploadStreamData:
      return .put
    case .registerClient, .createUser, .refreshToken, .uploadSyncActions:
      return .post
    case .getContextHandlers, .getStreamData:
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
    case .updateUserInfo(_, _, let deviceToken, let userName):
      var paramaters: [String : Any] = [:]
      if let token = deviceToken {
        paramaters["deviceToken"] = token
      }
      if let name = userName {
        paramaters["userName"] = name
      }
      return paramaters
    case .refreshToken(let expiredToken, let refreshToken):
      return [
        "access_token" : expiredToken,
        "refresh_token": refreshToken
      ]
    case .getContextHandlers:
      return nil
    case .uploadContextEvents(_, _, let eventsJSON):
      return [
        "events": eventsJSON
      ]
    case .getStreamData(_, _, let start, let stop, let types):
      return [
        "start": start.milliseconds,
        "stop": stop.milliseconds,
        "types": types.map { $0.rawValue }.joined(separator: ",")
      ]
    case .uploadStreamData(_, _, let dataJSON):
      return [
        "data": dataJSON
      ]
    case .uploadSyncActions(_, _, let actionsJSON):
      return [
        "actions": actionsJSON
      ]
    }
  }

  var sampleData: Data {
    switch self {
    case .registerClient, .registerUser, .createUser, .refreshToken:
      return futureExpiringTokenFromData(stubbedResponse("Token"))
    case .getContextHandlers, .getStreamData:
      return "[]".utf8Encoded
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
    case .updateUserInfo, .uploadContextEvents, .getContextHandlers, .uploadStreamData, .getStreamData, .uploadSyncActions:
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
