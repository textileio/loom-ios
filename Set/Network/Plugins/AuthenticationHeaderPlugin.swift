import Moya

class AuthenticationHeaderPlugin: PluginType {
  func prepare(_ request: URLRequest, target: SetAPI) -> URLRequest {
    guard let token = TokenData.instance.tokenForScope(tokenScope: target.tokenScope) else { return request }
    var request = request
    request.setValue("Bearer \(token)", forHTTPHeaderField: "Authorization")
    return request
  }
}
