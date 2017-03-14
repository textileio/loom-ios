import Foundation
import Moya
import RxSwift

class AuthenticatedProvider: RxMoyaProvider<SetAPI> {
  
  weak var apiClient: SetAPIClient!
  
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
  
  override func request(_ endpoint: SetAPI) -> Observable<Response> {
    return _request(endpoint)
  }
  
  private func _request(_ endpoint: SetAPI, isRetry: Bool = false) -> Observable<Response> {
    return Observable.deferred {
      let actualRequest = super.request(endpoint)
      return self.authenticateEndpoint(endpoint)
        .flatMap { _ in
          return actualRequest
        }
        .flatMap { [weak self] response -> Observable<Response> in
          guard let `self` = self else { throw SetError.internalError }
          if response.statusCode == 401 {
            if isRetry {
              return Observable.just(response)
            }
            if endpoint.tokenScope == .client {
              return self.apiClient.registerClient()
                .flatMap { _ in
                  return self._request(endpoint, isRetry: true)
                }
            } else if endpoint.tokenScope == .user {
              return self.apiClient.registerUser()
                .flatMap { _ in
                  return self._request(endpoint, isRetry: true)
                }
            }
          }
          return Observable.just(response)
        }
    }
  }
  
  private func authenticateEndpoint(_ endpoint: SetAPI) -> Observable<Void> {
    let tokenScope = endpoint.tokenScope
    
    if case .none = tokenScope {
      // We don't need a token, just let things proceed
      return Observable.just(())
    }
    
    let token = TokenData.instance.tokenForScope(tokenScope)
    
    if let subjectId = apiClient.configuration.subjectId(forTokenScope: tokenScope), token?.isValidForSubjectId(subjectId) == true {
      // We have a valid token, bypass updating the token
      return Observable.just(())
    }
    
    return tokenRequest(refreshingToken: token, withScope: tokenScope).map { _ in return () }
  }
  
  private func tokenRequest(refreshingToken token: Token?, withScope tokenScope: TokenScope) -> Observable<Token> {
    if let token = token {
      return  apiClient.refreshToken(token, forScope: tokenScope)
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
