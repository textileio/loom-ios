import Foundation

extension ObservableType where Self.E == (response: HTTPURLResponse, data: Data) {
  func filterSuccessfulStatusCodes() -> Observable<(response: HTTPURLResponse, data: Data)> {
    return self.map { responseAndData in
      if (200...399).contains(responseAndData.0.statusCode) {
        return responseAndData
      } else {
        throw NetworkError.statusCode(response: responseAndData.0, data: responseAndData.1)
      }
    }
  }
}

extension ObservableType where Self.E == (response: HTTPURLResponse, data: Data) {
  func mapJSON(failsOnEmptyData: Bool = true) -> Observable<Any> {
    return self
      .filterSuccessfulStatusCodes()
      .map { response, data in
        do {
          return try JSONSerialization.jsonObject(with: data, options: .allowFragments)
        } catch {
          if data.count < 1 && !failsOnEmptyData {
            return NSNull()
          }
          throw NetworkError.jsonMapping(response: response, data: data)
        }
      }
  }
}

extension ObservableType where Self.E == (response: HTTPURLResponse, data: Data) {
  func toToken(withScope scope: TokenScope) -> Observable<Token> {
    return self
      .mapJSON()
      .map { json -> Token in
        guard let dict = json as? [String : Any],
              let accessToken = dict["access_token"] as? String,
              let expiresAt = dict["expires_at"] as? Double,
              let refreshToken = dict["refresh_token"] as? String,
              let refreshExpiresAt = dict["refresh_expires_at"] as? Double,
              let subjectId = dict["subject_id"] as? String else {
          throw SetError.jsonDecodingError
        }
        let token = Token(
          accessToken: accessToken,
          accessTokenExpiration: Date(timeIntervalSince1970: expiresAt),
          refreshToken: refreshToken,
          refreshTokenExpiration: Date(timeIntervalSince1970: refreshExpiresAt),
          subjectId: subjectId,
          scope: scope
        )
        return token
      }
  }
}

internal enum NetworkError: Error {
  case statusCode(response: HTTPURLResponse?, data: Data?)
  case jsonMapping(response: HTTPURLResponse?, data: Data?)
  case stubResponseCreation
  case malformedEndpoint
  case jsonSerialization
  case invalidResponse
}

internal enum HTTPMethod: String {
  case get = "GET"
  case post = "POST"
  case put = "PUT"
}

internal final class Network {

  weak var apiClient: SetAPIClient!
  private let shouldStub: Bool
  private let stubResponseGenerator: (SetAPI) -> (Int, Data)

  private let sessionConfig: URLSessionConfiguration = {
    var config = URLSessionConfiguration.default
    config.timeoutIntervalForRequest = 5
    config.timeoutIntervalForResource = 30
    return config
  }()
  private lazy var session: URLSession = URLSession(configuration: self.sessionConfig)

  func request(_ target: SetAPI, isRetry: Bool = false, completion: @escaping (Data?, HTTPURLResponse?, Error?) -> Void) {
    let actualRequest: (@escaping (Data?, URLResponse?, Error?) -> Void) -> Void
    if self.shouldStub {
      let sampleResponseData = self.stubResponseGenerator(target)
      if let url = self.createUrl(forTarget: target),
        let httpResponse = HTTPURLResponse(url: url, statusCode: sampleResponseData.0, httpVersion: nil, headerFields: nil) {
        actualRequest = { completion in
          completion(sampleResponseData.1, httpResponse, nil)
        }
      } else {
        actualRequest = { completion in
          completion(nil, nil, NetworkError.stubResponseCreation)
        }
      }
    } else {
      do {
        let urlRequest = try self.createRequest(forTarget: target)
        actualRequest = { completion in
          self.session.dataTask(with: urlRequest, completionHandler: completion).resume()
        }
      } catch {
        actualRequest = { completion in
          completion(nil, nil, error)
        }
      }
    }
    authenticateEndpoint(target) { error in
      if let error = error {
        completion(nil, nil, error)
        return
      }
      actualRequest { data, response, error in
        if let error = error {
          completion(data, response as? HTTPURLResponse, error)
          return
        }
        guard let response = response as? HTTPURLResponse else {
          completion(data, nil, NetworkError.invalidResponse)
          return
        }
        if response.statusCode == 401 {
          if isRetry {
            completion(data, response, error)
            return
          }
          if target.tokenScope == .client {
            // TODO: Implement self.apiClient.registerClient
            self.apiClient.registerClient { _, _ in
              self.request(target, isRetry: true, completion: completion)
            }
            return
          } else if target.tokenScope == .user {
            // TODO: Implement self.apiClient.registerUser
            self.apiClient.registerUser { _, _ in
              self.request(target, isRetry: true, completion: completion)
            }
            return
          }
        }
        completion(data, response, error)
      }
    }
  }

  func request(_ target: SetAPI, isRetry: Bool = false) -> Observable<(response: HTTPURLResponse, data: Data)> {
    return Observable.deferred { [unowned self] in
      let actualRequest: Observable<(response: HTTPURLResponse, data: Data)>
      if self.shouldStub {
        let sampleResponseData = self.stubResponseGenerator(target)
        if let url = self.createUrl(forTarget: target),
           let httpResponse = HTTPURLResponse(url: url, statusCode: sampleResponseData.0, httpVersion: nil, headerFields: nil) {
          actualRequest = Observable.just((httpResponse, sampleResponseData.1))
        } else {
          actualRequest = Observable.error(NetworkError.stubResponseCreation)
        }
      } else {
        let urlRequest = try self.createRequest(forTarget: target)
        actualRequest = self.session.rx.response(request: urlRequest)
      }
      return self.authenticateEndpoint(target)
        .flatMap { _ in
          return actualRequest
        }
        .observeOn(MainScheduler.instance)
        .flatMap { [unowned self] response, data -> Observable<(response: HTTPURLResponse, data: Data)> in
          if response.statusCode == 401 {
            if isRetry {
              return Observable.just((response, data))
            }
            if target.tokenScope == .client {
              return self.apiClient.registerClient()
                .flatMap { _ in
                  return self.request(target, isRetry: true)
                }
            } else if target.tokenScope == .user {
              return self.apiClient.registerUser()
                .flatMap { _ in
                  return self.request(target, isRetry: true)
                }
            }
          }
          return Observable.just((response, data))
        }
    }
  }

  init(
    shouldStub: Bool = false,
    stubResponseGenerator: @escaping (SetAPI) -> (Int, Data) = { target in return (200, target.sampleData) }
  ) {
    self.shouldStub = shouldStub
    self.stubResponseGenerator = stubResponseGenerator
  }

  private func createUrl(forTarget target: SetAPI) -> URL? {
    // Build the URL with path and possible query items
    var urlComponents = URLComponents(url: target.baseURL, resolvingAgainstBaseURL: false)
    urlComponents?.path = target.path

    if target.method == .get, let parameters = target.parameters {
      var queryItems: [URLQueryItem] = []
      for element in parameters {
        let stringValue = String(describing: element.value)
        queryItems.append(URLQueryItem(name: element.key, value: stringValue))
      }
      urlComponents?.queryItems = queryItems
    }

    return urlComponents?.url
  }

  private func createRequest(forTarget target: SetAPI) throws -> URLRequest {
    guard let url = createUrl(forTarget: target) else {
      throw NetworkError.malformedEndpoint
    }

    // Build the request

    var request = URLRequest(url: url)
    request.httpMethod = target.method.rawValue

    if target.method != .get, let parameters = target.parameters {
      guard let jsonData = try? JSONSerialization.data(withJSONObject: parameters, options: []) else {
        throw NetworkError.jsonSerialization
      }
      request.httpBody = jsonData
      request.setValue("application/json; charset=utf-8", forHTTPHeaderField: "Content-Type")
    }

    // Add auth header
    if let token = TokenData.instance.tokenForScope(target.tokenScope) {
      request.setValue("Bearer \(token.accessToken)", forHTTPHeaderField: "Authorization")
    }

    return request
  }

  private func authenticateEndpoint(_ endpoint: SetAPI, completion: @escaping (Error?) -> Void) {
    let tokenScope = endpoint.tokenScope
    if case .none = tokenScope {
      // We don't need a token, just let things proceed
      completion(nil)
      return
    }
    let token = TokenData.instance.tokenForScope(tokenScope)
    if let subjectId = apiClient.configuration.subjectId(forTokenScope: tokenScope), token?.isValidForSubjectId(subjectId) == true {
      // We already have a valid token
      completion(nil)
      return
    }
    tokenRequest(refreshingToken: token, withScope: tokenScope) { _, error in
      completion(error)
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

  private func tokenRequest(refreshingToken token: Token?, withScope tokenScope: TokenScope, completion: @escaping (Token?, Error?) -> Void) {
    if let token = token {
      apiClient.refreshToken(token, forScope: tokenScope, completion: completion)
    } else {
      switch tokenScope {
      case .client:
        apiClient.registerClient(completion: completion)
      case .user:
        return apiClient.registerUser(completion: completion)
      case .none:
        completion(nil, nil) // This can't happen
      }
    }
  }

  private func tokenRequest(refreshingToken token: Token?, withScope tokenScope: TokenScope) -> Observable<Token> {
    if let token = token {
      return  apiClient.refreshToken(token, forScope: tokenScope)
        .catchError { [weak self] e -> Observable<Token> in
          guard let `self` = self else {
            throw SetError.internalError
          }

          // If we have any error other than 401 from the server, just let the request error out
          guard let error = e as? NetworkError,
                case .statusCode(let response, _) = error,
                response.statusCode == 401 else {
            throw e
          }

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
