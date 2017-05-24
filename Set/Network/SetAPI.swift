import Moya

enum SetAPI {
  case registerClient(clientId: String, clientSecret: String, bundleId: String)
  case registerUser(clientId: String, userId: String)
  case createUser(clientId: String)
  case refreshToken(expiredToken: String, refreshToken: String)
  case uploadPoints(clientId: String, userId: String, pointsJSON: [[String: Any]])
  case getPoints(clientId: String, userId: String, start: Date, stop: Date)
  case syncSketches(clientId: String, userId: String, actionsJSON: [[String: Any]])
}

extension SetAPI: TargetType {

  var baseURL: URL {
    for bundle in Bundle.allFrameworks {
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
    case .refreshToken:
      return "/auth/access_token"
    case .uploadPoints(let clientId, let userId, _), .getPoints(let clientId, let userId, _, _):
      return "/applications/\(clientId)/users/\(userId)/points"
    case .syncSketches(let clientId, let userId, _):
      return "/applications/\(clientId)/users/\(userId)/sketches"
    }
  }

  var method: Moya.Method {
    switch self {
    case .registerUser, .uploadPoints:
      return .put
    case .registerClient, .createUser, .refreshToken, .syncSketches:
      return .post
    case .getPoints:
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
    case .uploadPoints(_, _, let pointsJSON):
      return [
        "features": pointsJSON,
        "type": "FeatureCollection"
      ]
    case .getPoints(_, _, let start, let stop):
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
    default:
      return "".utf8Encoded
    }
  }

  var task: Task {
    switch self {
    case .registerClient, .registerUser, .createUser, .refreshToken, .uploadPoints, .getPoints, .syncSketches:
      return .request
    }
  }

  var parameterEncoding: Moya.ParameterEncoding {
    switch self {
    case .registerClient, .registerUser, .createUser, .refreshToken, .uploadPoints, .syncSketches:
      return JSONEncoding.default
    case .getPoints:
      return URLEncoding.queryString
    }
  }
}

// MARK - Custom stuff

extension SetAPI {
  
  var tokenScope: TokenScope {
    switch self {
    case .registerClient:
      return .none
    case .registerUser, .createUser:
        return .client
    case .uploadPoints, .getPoints, .syncSketches:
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
