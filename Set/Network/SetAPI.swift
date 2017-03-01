import Moya

enum SetAPI {
  case registerClient(clientId: String, clientSecret: String)
  case registerUser(clientId: String, userId: String) // access token handled elsewhere?
  case createUser(clientId: String)
  case signUp(displayName: String, authorization: String)
  case login(authorization: String)
  case verify(userId: String, token: String)
  case uploadPoints(clientId: String, userId: String, pointsJSON: [[String: Any]])
  case getPoints(clientId: String, userId: String, start: Date, stop: Date)
  case uploadClusters(userId: String, clustersJSON: [[String: Any]])
  case geocodeVenues(userId: String, longitude: Double, latitude: Double)
}

extension SetAPI: TargetType {

  static let endpointClosure: MoyaProvider<SetAPI>.EndpointClosure = { (target: SetAPI) -> Endpoint<SetAPI> in
    let defaultEndpoint = MoyaProvider.defaultEndpointMapping(for: target)
    let withEncoding = defaultEndpoint.adding(newParameterEncoding: target.parameterEncoding)
    if let headers = target.additionalHeaders {
      return withEncoding.adding(newHTTPHeaderFields: headers)
    }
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
    case .registerUser(let clientId, _), .createUser(let clientId, _):
      return "/applications/\(clientId)/users/register"
    case .signUp:
      return "/users"
    case .login:
      return "/users/login"
    case .verify(let userId, _):
      return "/users/\(userId)/verify"
    case .uploadPoints(let clientId, let userId, _), .getPoints(let clientId, let userId, _, _):
      return "/applications/\(clientId)/users/\(userId)/points"
    case .uploadClusters(let userId, _):
      return "/users/\(userId)/clusters"
    case .geocodeVenues(let userId, _, _):
      return "/users/\(userId)/geocoder/venues"
    }
  }

  var method: Moya.Method {
    switch self {
    case .registerUser:
      return .put
    case .registerClient, .createUser, .signUp, .login, .verify, .uploadPoints, .uploadClusters:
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
      return [:]
    case .signUp(let displayName, _):
      return [
        "display_name": displayName
      ]
    case .login(let authorization):
      return ["x-set-authorization": authorization]
    case .verify(_, _):
      return [:]
    case .uploadPoints(_, let pointsJSON):
      return [
        "features": pointsJSON,
        "type": "FeatureCollection"
      ]
    case .getPoints(_, let start, let stop):
      return [
        "start": start.iso8601,
        "stop": stop.iso8601
      ]
    case .uploadClusters(_, let clustersJSON):
      return [
        "features": clustersJSON,
        "type": "FeatureCollection"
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
    case .signUp, .login, .verify:
      return "".utf8Encoded
    case .uploadPoints, .uploadClusters, .getPoints, .geocodeVenues:
      return "".utf8Encoded
    }
  }

  var task: Task {
    switch self {
    case .registerClient, .registerUser, .createUser, .signUp, .login, .verify, .uploadPoints, .getPoints, .geocodeVenues, .uploadClusters:
      return .request
    }
  }

  var parameterEncoding: Moya.ParameterEncoding {
    switch self {
    case .registerClient, .registerUser, .createUser, .signUp, .login, .verify, .uploadPoints, .uploadClusters, .geocodeVenues:
      return JSONEncoding.default
    case .getPoints:
      return URLEncoding.queryString
    }
  }

  var additionalHeaders: [String: String]? {
    switch self {
    case .signUp(_, let authorization):
      return ["x-set-authorization": authorization]
    case .verify(_, let token):
      return ["Authorization": "Bearer \(token)"]
    default:
      return nil
    }
  }

}
