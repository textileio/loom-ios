import Moya
import Result

class AuthenticationHeaderPlugin: PluginType {
  func prepare(_ request: URLRequest, target: TargetType) -> URLRequest {
    guard let target = target as? SetAPI, let token = TokenData.instance.tokenForScope(target.tokenScope) else { return request }
    var request = request
    request.setValue("Bearer \(token.accessToken)", forHTTPHeaderField: "Authorization")
    return request
  }
}
