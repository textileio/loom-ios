import Moya
import Result

class AuthenticationHeaderPlugin: PluginType {
  
  private var token: String?
  
  func prepare(_ request: URLRequest, target: TargetType) -> URLRequest {
    guard let token = token else { return request }
    var request = request
    request.setValue("Bearer \(token)", forHTTPHeaderField: "Authorization")
    return request
  }
  
  func didReceive(_ result: Result<Response, Moya.Error>, target: TargetType) {
    if case .success(let response) = result,
      let httpResponse = response.response as? HTTPURLResponse,
      let token = httpResponse.allHeaderFields["x-set-token"] as? String {
      self.token = token
    }
  }
  
}
