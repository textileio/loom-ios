import CoreLocation
import CoreMotion

internal final class LoomAPIClient {

  let configuration: Configuration
  let credentials: Credentials

  init(configuration: Configuration, credentials: Credentials) {
    self.configuration = configuration
    self.credentials = credentials
    self.configuration.network.apiClient = self
  }

  func registerClient(completion: @escaping (Token?, HTTPURLResponse?, Error?) -> Void) {
    guard let bundleId = configuration.bundleId else {
      completion(nil, nil, LoomError.missingBundleId)
      return
    }
    configuration.network.request(.registerClient(clientId: credentials.clientId, clientSecret: credentials.clientSecret, bundleId: bundleId)) { data, response, error in
      if let error = error {
        completion(nil, response, error)
        return
      }
      self.toToken(data: data, response: response, scope: .client, withCompletion: completion)
    }
  }

  func registerUser(completion: @escaping (Token?, HTTPURLResponse?, Error?) -> Void) {
    configuration.network.request(.registerUser(clientId: credentials.clientId, userId: configuration.userId)) { data, response, error in
      if let error = error {
        completion(nil, response, error)
        return
      }
      self.toToken(data: data, response: response, scope: .user, withCompletion: completion)
    }
  }

  func createUser(completion: @escaping (Token?, HTTPURLResponse?, Error?) -> Void) {
    configuration.network.request(.createUser(clientId: credentials.clientId), completion: { data, response, error in
      if let error = error {
        completion(nil, response, error)
        return
      }
      self.toToken(data: data, response: response, scope: .user, withCompletion: completion)
    })
  }

  func updateUserInfo(deviceToken: String? = nil, userName: String? = nil, completion: @escaping (HTTPURLResponse?, Error?) -> Void) {
    configuration.network.request(.updateUserInfo(clientId: credentials.clientId, userId: configuration.userId, deviceToken: deviceToken, userName: userName)) { _, response, error in
      completion(response, error)
    }
  }

  func refreshToken(_ token: Token, forScope scope: TokenScope, completion: @escaping (Token?, HTTPURLResponse?, Error?) -> Void) {
    configuration.network.request(.refreshToken(expiredToken: token.accessToken, refreshToken: token.refreshToken)) { data, response, error in
      if let error = error {
        completion( nil, response, error)
        return
      }
      // 401, the refresh token was no good
      if response?.statusCode == 401 {
        switch scope {
        case .client:
          self.registerClient(completion: completion)
          return
        case .user:
          self.registerUser(completion: completion)
          return
        case .none:
          completion(nil, response, nil)
          return
        }
      }
      self.toToken(data: data, response: response, scope: scope, withCompletion: completion)
    }
  }

  func uploadStreamData(data: [StreamData], completion: @escaping (HTTPURLResponse?, Error?) -> Void) {
    let dataJSON = data.map { $0.toJSON() }
    configuration.network.request(.uploadStreamData(clientId: credentials.clientId, userId: configuration.userId, dataJSON: dataJSON)) { _, response, error in
      completion(response, error)
    }
  }

  func getStreamData(start: Date, stop: Date, types: StreamType..., completion: @escaping (StreamRequest?, HTTPURLResponse?, Error?) -> Void) {
    configuration.network.request(.getStreamData(clientId: credentials.clientId, userId: configuration.userId, start: start, stop: stop, types: types)) { d, response, error in
      if let error = error {
        completion(nil, response, error)
        return
      }
      guard let data = d, let stringResponse = String.init(data: data, encoding: .utf8) else {
        completion(StreamRequest(), response, nil)
        return
      }
      let strings: [String] = stringResponse.components(separatedBy: "\n")
      let ticksJSON: [[String : Any]] = strings.flatMap { string in
        guard let jsonData = string.data(using: .utf8),
          let json = try? JSONSerialization.jsonObject(with: jsonData, options: .allowFragments),
          let dict = json as? [String : Any]
        else {
          return nil
        }
        return dict
      }
      let ticks = ticksJSON.flatMap { tickJSON -> Tick? in
        let timestampISO = Date.fromJSON(value: tickJSON["timestamp_iso"])
        guard let id = tickJSON["id"] as? String,
          let timestamp = Date.fromJSON(value: tickJSON["timestamp"]),
          let tickData = tickJSON["data"] as? [String : Any],
          let tick = Tick(id: id, created: timestampISO ?? timestamp, json: tickData)
        else {
            return nil
        }
        return tick
      }
      completion(StreamRequest(ticks: ticks), response, nil)
    }
  }

  func uploadFeatureSets(_ featureSets: [[String : Any]], completion: @escaping (HTTPURLResponse?, Error?) -> Void) {
    configuration.network.request(.uploadFeatureSets(clientId: credentials.clientId, userId: configuration.userId, featureSets: featureSets)) { _, response, error in
      completion(response, error)
    }
  }

  func subjectId(forTokenScope tokenScope: TokenScope) -> String? {
    switch tokenScope {
    case .client:
      return credentials.clientId
    case .user:
      return configuration.userId
    case .none:
      return nil
    }
  }

  private func toToken(data: Data?, response: HTTPURLResponse?, scope: TokenScope, withCompletion completion: @escaping (Token?, HTTPURLResponse?, Error?) -> Void) {
    guard
      let jsonData = data,
      let json = try? JSONSerialization.jsonObject(with: jsonData, options: .allowFragments),
      let dict = json as? [String : Any],
      let accessToken = dict["access_token"] as? String,
      let expiresAt = dict["expires_at"] as? Double,
      let refreshToken = dict["refresh_token"] as? String,
      let refreshExpiresAt = dict["refresh_expires_at"] as? Double,
      let subjectId = dict["subject_id"] as? String
    else {
      completion(nil, response, NetworkError.jsonMapping(response: response, data: data))
      return
    }
    let token = Token(
      accessToken: accessToken,
      accessTokenExpiration: Date(timeIntervalSince1970: expiresAt),
      refreshToken: refreshToken,
      refreshTokenExpiration: Date(timeIntervalSince1970: refreshExpiresAt),
      subjectId: subjectId,
      scope: scope
    )
    do {
      try TokenData.instance.set(token: token)
      completion(token, response, nil)
    } catch {
      completion(nil, response, error)
    }
  }
}
