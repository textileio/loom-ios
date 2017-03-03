import Foundation
import Moya
import RxSwift
import SwiftyJSON

class AuthenticatedProvider: RxMoyaProvider<SetAPI> {
  
  override public init(
    endpointClosure: @escaping MoyaProvider<SetAPI>.EndpointClosure = MoyaProvider.defaultEndpointMapping,
    requestClosure: @escaping MoyaProvider<SetAPI>.RequestClosure = MoyaProvider.defaultRequestMapping,
    stubClosure: @escaping MoyaProvider<SetAPI>.StubClosure = MoyaProvider.neverStub,
    manager: Manager = RxMoyaProvider<SetAPI>.defaultAlamofireManager(),
    plugins: [PluginType] = [],
    trackInflights: Bool = false
  ) {
    super.init(endpointClosure: endpointClosure, requestClosure: requestClosure, stubClosure: stubClosure, manager: manager, plugins: plugins, trackInflights: trackInflights)
  }
  
  func tokenRequest(endpoint: SetAPI) -> Observable<Void> {
    
    // TODO: Get these from somewhere
    let clientId = "asdf"
    let clientSecret = "ASDf"
    let userId: String? = "Adsf"
    
    let tokenScope = endpoint.tokenScope
    
    if case .none = tokenScope {
      // We don't need a token, just let things proceed
      return Observable.just(())
    }
    
    let tokenRequest: Observable<Token>
    
    if let token = TokenData.instance.tokenForScope(tokenScope: tokenScope) {
      guard !token.valid else {
        // We have a valid token, bypass updating the token
        return Observable.just(())
      }
      tokenRequest =  refreshToken(token)
        .catchError { [weak self] e -> Observable<Token> in
          guard let `self` = self else { throw SetError.internalError }
          guard let error = e as? MoyaError,
            case .statusCode(let response) = error,
            response.statusCode == 401
          else { throw e }
          
          // The refresh token was no good
          switch tokenScope {
          case .client:
            // Register the client
            return self.registerClient(withId: clientId, andSecret: clientSecret)
          case .user:
            // Register the user
            guard let userId = userId else { throw SetError.internalError }
            return self.registerUser(withId: userId, forClientId: clientId)
          default:
            throw SetError.internalError // This can't happen
          }
        }
    } else {
      switch tokenScope {
      case .client:
        tokenRequest = registerClient(withId: clientId, andSecret: clientSecret)
      case .user:
        if let userId = userId {
          tokenRequest = registerUser(withId: userId, forClientId: clientId)
        } else {
          tokenRequest = createUser(forClientId: clientId)
        }
      default:
        return Observable.error(SetError.internalError) // This can't happen
      }
    }
    
    return tokenRequest
      .do(onNext: { token in
        TokenData.instance.set(token: token, forScope: tokenScope)
      })
      .map { _ in return () }
  }
  
  func refreshToken(_ token: Token) -> Observable<Token> {
    return self.request(.refreshToken(expiredToken: token.accessToken, refreshToken: token.refreshToken))
      .filterSuccessfulStatusCodes()
      .toToken()
  }
  
  func registerClient(withId id: String, andSecret secret: String) -> Observable<Token> {
    return self.request(.registerClient(clientId: id, clientSecret: secret))
      .filterSuccessfulStatusCodes()
      .toToken()
  }
  
  func registerUser(withId userId: String, forClientId clientId: String) -> Observable<Token> {
    return self.request(.registerUser(clientId: clientId, userId: userId))
      .filterSuccessfulStatusCodes()
      .toToken()
  }
  
  func createUser(forClientId clientId: String) -> Observable<Token> {
    return self.request(.createUser(clientId: clientId))
      .filterSuccessfulStatusCodes()
      .toToken()
  }
  
  override func request(_ endpoint: SetAPI) -> Observable<Response> {
    let actualRequest = super.request(endpoint)
    return self.tokenRequest(endpoint: endpoint)
      .flatMap { _ in
        return actualRequest
      }
  }
  
}

extension ObservableType where Self.E == Moya.Response {
  func toToken() -> Observable<Token> {
    return self
      .mapJSON()
      .map { JSON($0) }
      .map { json -> Token in
        guard
          let accessToken = json["access_token"].string,
          let expiresAt = json["expires_at"].double,
          let refreshToken = json["refresh_token"].string,
          let subjectId = json["subject_id"].string
          else {
            throw SetError.jsonDecodingError
        }
        return Token(accessToken: accessToken, accessTokenExpiration: Date(timeIntervalSince1970: expiresAt), refreshToken: refreshToken, subjectId: subjectId)
    }
  }
}
