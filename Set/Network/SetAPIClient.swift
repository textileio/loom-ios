import Moya
import RxSwift

class SetAPIClient {
  
  lazy private var provider:RxMoyaProvider<SetAPI> = RxMoyaProvider(endpointClosure: SetAPI.endpointClosure, plugins: [AuthenticationHeaderPlugin(), NetworkLoggerPlugin(verbose: true)])
  
  func login(withAppToken appToken: String) -> Observable<Response> {
    return provider
      .request(.login(authorization: appToken))
      .filterSuccessfulStatusCodes()
  }
  
  fileprivate init() {
    
  }
  
}

extension SetAPIClient {
  static let instance = SetAPIClient()
}
