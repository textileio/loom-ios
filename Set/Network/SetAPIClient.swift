import CoreLocation
import CoreMotion

internal final class SetAPIClient {

  let configuration: Configuration

  init(configuration: Configuration) {
    self.configuration = configuration
    self.configuration.network.apiClient = self
  }

  func registerClient() -> Observable<Token> {
    guard let bundleId = configuration.bundleId else {
      return Observable.error(SetError.missingBundleId)
    }
    return configuration.network.request(.registerClient(clientId: configuration.clientId, clientSecret: configuration.clientSecret, bundleId: bundleId))
      .filterSuccessfulStatusCodes()
      .toToken()
      .do(onNext: { token in
        TokenData.instance.set(token: token, forScope: .client)
      })
  }

  func registerUser() -> Observable<Token> {
    return configuration.network.request(.registerUser(clientId: configuration.clientId, userId: configuration.userId))
      .filterSuccessfulStatusCodes()
      .toToken()
      .do(onNext: { token in
        TokenData.instance.set(token: token, forScope: .user)
      })
  }

  func createUser() -> Observable<Token> {
    return configuration.network.request(.createUser(clientId: configuration.clientId))
      .filterSuccessfulStatusCodes()
      .toToken()
      .do(onNext: { token in
        TokenData.instance.set(token: token, forScope: .user)
      })
  }

  func updateUserInfo(deviceToken: String? = nil, userName: String? = nil) -> Observable<Void> {
    return configuration.network.request(.updateUserInfo(clientId: configuration.clientId, userId: configuration.userId, deviceToken: deviceToken, userName: userName))
      .filterSuccessfulStatusCodes()
      .map { _ in return }
  }

  func refreshToken(_ token: Token, forScope scope: TokenScope) -> Observable<Token> {
    return configuration.network.request(.refreshToken(expiredToken: token.accessToken, refreshToken: token.refreshToken))
      .filterSuccessfulStatusCodes()
      .toToken()
      .do(onNext: { token in
        TokenData.instance.set(token: token, forScope: scope)
      })
  }

  func uploadContextEvents(events: [RealmContextEvent]) -> Observable<Void> {
    let eventsJSON = events.map { $0.toJSON() }
    return configuration.network.request(.uploadContextEvents(clientId: configuration.clientId, userId: configuration.userId, eventsJSON: eventsJSON))
      .filterSuccessfulStatusCodes()
      .map { _ in return }
  }

  func getRemoteContextHandlers() -> Observable<[ContextHandler]> {
    return configuration.network.request(.getContextHandlers(clientId: configuration.clientId, userId: configuration.userId))
      .filterSuccessfulStatusCodes()
      .mapJSON()
      .map { json -> [ContextHandler] in
        guard let recipes = json as? [Any] else { return [] }
        return recipes
          .map { recipe -> ContextHandler? in
            guard let json = recipe as? [String : Any] else { return nil }
            return ContextHandler(json: json)
          }
          .flatMap { $0 }
      }
  }

  func uploadStreamData(data: [StreamData]) -> Observable<Void> {
    let dataJSON = data.map { $0.toJSON() }
    return configuration.network.request(.uploadStreamData(clientId: configuration.clientId, userId: configuration.userId, dataJSON: dataJSON))
      .filterSuccessfulStatusCodes()
      .map { _ in return }
  }

  func getStreamData(start: Date, stop: Date, types: StreamType...) -> Observable<StreamRequest> {
    return configuration.network.request(.getStreamData(clientId: configuration.clientId, userId: configuration.userId, start: start, stop: stop, types: types))
      .filterSuccessfulStatusCodes()
      .mapJSON()
      .map { data -> StreamRequest in
        guard let json = data as? [String: Any],
              let ticksJSON = json["ticks"] as? [[String : Any]] else {
          return StreamRequest()
        }
        var ticks: [Tick] = []
        for tickJSON in ticksJSON {
          guard let id = tickJSON["id"] as? String,
                let timestamp = (tickJSON["timestamp"] as? Int).flatMap({
                  Date(millisecondsSince1970: $0)
                }),
                let tickData = tickJSON["data"] as? [String : Any],
                let tick = Tick(id: id, created: timestamp, json: tickData) else {
            continue
          }
          ticks.append(tick)
        }
        return StreamRequest(ticks: ticks)
      }
  }

  func uploadSyncActions(actions: [SyncAction]) -> Observable<[SyncAction]> {
    let actionsJSON = actions.map { $0.toJSON() }
    return configuration.network.request(.uploadSyncActions(clientId: configuration.clientId, userId: configuration.userId, actionsJSON: actionsJSON))
      .filterSuccessfulStatusCodes()
      .map { _ in return actions }
  }
}
