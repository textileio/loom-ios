import Moya

enum SetAPI {
  case registerClient(clientId: String, clientSecret: String)
  case registerUser(clientId: String, userId: String)
  case createUser(clientId: String)
  case refreshToken(expiredToken: String, refreshToken: String)
  case uploadPoints(clientId: String, userId: String, pointsJSON: [[String: Any]])
  case getPoints(clientId: String, userId: String, start: Date, stop: Date)
  case geocodeVenues(userId: String, longitude: Double, latitude: Double)
}

extension SetAPI: TargetType {

  static let endpointClosure: MoyaProvider<SetAPI>.EndpointClosure = { (target: SetAPI) -> Endpoint<SetAPI> in
    let defaultEndpoint = MoyaProvider.defaultEndpointMapping(for: target)
    let withEncoding = defaultEndpoint.adding(newParameterEncoding: target.parameterEncoding)
    return withEncoding
  }

  var baseURL: URL {
    for bundle in Bundle.allFrameworks {
      if let url = bundle.object(forInfoDictionaryKey: "SetAPIUrl") as? String {
        return URL(string: url)!
      }
    }
    return URL(string: "http://localhost:8000")!
  }

  var path: String {
    switch self {
    case .registerClient:
      return "/applications/register"
    case .registerUser(let clientId, _), .createUser(let clientId):
      return "/applications/\(clientId)/users/register"
    case .refreshToken:
      return "/auth/token"
    case .uploadPoints(let clientId, let userId, _), .getPoints(let clientId, let userId, _, _):
      return "/applications/\(clientId)/users/\(userId)/points"
    case .geocodeVenues(let userId, _, _):
      return "/users/\(userId)/geocoder/venues"
    }
  }

  var method: Moya.Method {
    switch self {
    case .registerUser:
      return .put
    case .registerClient, .createUser, .refreshToken, .uploadPoints:
      return .post
    case .getPoints, .geocodeVenues:
      return .get
    }
  }

  var parameters: [String : Any]? {
    switch self {
    case .registerClient(let clientId, let clientSecret):
      return [
        "client_id": clientId,
        "client_secret": clientSecret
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
        "start": start.iso8601,
        "stop": stop.iso8601
      ]
    case .geocodeVenues(_, let longitude, let latitude):
      return [
        "latitude": latitude,
        "longitude": longitude
      ]
    }
  }

  var sampleData: Data {
    switch self {
    default:
      return "".utf8Encoded
    }
  }

  var task: Task {
    switch self {
    case .registerClient, .registerUser, .createUser, .refreshToken, .uploadPoints, .getPoints, .geocodeVenues:
      return .request
    }
  }

  var parameterEncoding: Moya.ParameterEncoding {
    switch self {
    case .registerClient, .registerUser, .createUser, .refreshToken, .uploadPoints, .geocodeVenues:
      return JSONEncoding.default
    case .getPoints:
      return URLEncoding.queryString
    }
  }
}

// MARK - Custom stuff

extension SetAPI {
  
  enum TokenScope {
    case none
    case client
    case user
  }
  
  var tokenScope: TokenScope {
    switch self {
    case .registerClient:
      return .none
    case .registerUser, .createUser:
        return .client
    case .uploadPoints, .getPoints:
      return .user
    default:
      return .none
    }
  }
}
