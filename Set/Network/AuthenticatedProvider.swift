import Foundation
import Moya
import RxSwift

class AuthenticatedProvider: RxMoyaProvider<SetAPI> {
  
  weak var apiClient: SetAPIClient!
  
  override func request(_ endpoint: SetAPI) -> Observable<Response> {
    let actualRequest = super.request(endpoint)
    return self.authenticateEndpoint(endpoint)
      .flatMap { _ in
        return actualRequest
      }
  }
  
  public override init(
    endpointClosure: @escaping MoyaProvider<SetAPI>.EndpointClosure = MoyaProvider.defaultEndpointMapping,
    requestClosure: @escaping MoyaProvider<SetAPI>.RequestClosure = MoyaProvider.defaultRequestMapping,
    stubClosure: @escaping MoyaProvider<SetAPI>.StubClosure = MoyaProvider.neverStub,
    manager: Manager = RxMoyaProvider<SetAPI>.defaultAlamofireManager(),
    plugins: [PluginType] = [],
    trackInflights: Bool = false
  ) {
    super.init(endpointClosure: endpointClosure, requestClosure: requestClosure, stubClosure: stubClosure, manager: manager, plugins: plugins, trackInflights: trackInflights)
  }
  
  private func authenticateEndpoint(_ endpoint: SetAPI) -> Observable<Void> {
    let tokenScope = endpoint.tokenScope
    
    if case .none = tokenScope {
      // We don't need a token, just let things proceed
      return Observable.just(())
    }
    
    let token = TokenData.instance.tokenForScope(tokenScope: tokenScope)
    
    if let subjectId = apiClient.configuration.subjectId(forTokenScope: tokenScope), token?.isValidForSubjectId(subjectId) == true {
      // We have a valid token, bypass updating the token
      return Observable.just(())
    }
    
    return tokenRequest(refreshingToken: token, withScope: tokenScope)
      .do(onNext: { token in
        TokenData.instance.set(token: token, forScope: tokenScope)
      })
      .map { _ in return () }
  }
  
  private func tokenRequest(refreshingToken token: Token?, withScope tokenScope: SetAPI.TokenScope) -> Observable<Token> {
    if let token = token {
      return  apiClient.refreshToken(token)
        .catchError { [weak self] e -> Observable<Token> in
          guard let `self` = self else { throw SetError.internalError }
          
          // If we have any error other than 401 from the server, just let the request error out
          guard let error = e as? MoyaError,
            case .statusCode(let response) = error,
            response.statusCode == 401
            else { throw e }
          
          // 401, the refresh token was no good
          switch tokenScope {
          case .client:
            // Register the client
            return self.apiClient.registerClient()
          case .user:
            // Register the user
            return self.apiClient.registerUser()
          default:
            throw SetError.internalError // This can't happen
          }
        }
    } else {
      switch tokenScope {
      case .client:
        return apiClient.registerClient()
      case .user:
        return apiClient.registerUser()
      default:
        return Observable.error(SetError.internalError) // This can't happen
      }
    }
  }
}
