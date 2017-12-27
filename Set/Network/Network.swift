import Foundation

//if (200...399).contains(responseAndData.0.statusCode) {
//  return responseAndData
//} else {
//  throw NetworkError.statusCode(response: responseAndData.0, data: responseAndData.1)
//}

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
    authenticateEndpoint(target) { response, error in
      if let error = error {
        completion(nil, response, error)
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
            self.apiClient.registerClient { _, _, _ in
              self.request(target, isRetry: true, completion: completion)
            }
            return
          } else if target.tokenScope == .user {
            self.apiClient.registerUser { _, _, _ in
              self.request(target, isRetry: true, completion: completion)
            }
            return
          }
        }
        completion(data, response, error)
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

  private func authenticateEndpoint(_ endpoint: SetAPI, completion: @escaping (HTTPURLResponse?, Error?) -> Void) {
    let tokenScope = endpoint.tokenScope
    if case .none = tokenScope {
      // We don't need a token, just let things proceed
      completion(nil, nil)
      return
    }
    let token = TokenData.instance.tokenForScope(tokenScope)
    if let subjectId = apiClient.configuration.subjectId(forTokenScope: tokenScope), token?.isValidForSubjectId(subjectId) == true {
      // We already have a valid token
      completion(nil, nil)
      return
    }
    tokenRequest(refreshingToken: token, withScope: tokenScope) { _, response, error in
      completion(response, error)
    }
  }

  private func tokenRequest(refreshingToken token: Token?, withScope tokenScope: TokenScope, completion: @escaping (Token?, HTTPURLResponse?, Error?) -> Void) {
    if let token = token {
      apiClient.refreshToken(token, forScope: tokenScope, completion: completion)
    } else {
      switch tokenScope {
      case .client:
        apiClient.registerClient(completion: completion)
      case .user:
        return apiClient.registerUser(completion: completion)
      case .none:
        completion(nil, nil, nil) // This can't happen
      }
    }
  }
}
