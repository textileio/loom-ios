import Foundation

public struct Configuration {

  public let clientId: String
  public let clientSecret: String
  internal let userId: String
  internal let bundleId: String?

  public init(clientId: String, clientSecret: String) {
    self.init(clientId: clientId, clientSecret: clientSecret, userId: UserId.value, bundleId: Bundle.main.bundleIdentifier)
  }

  internal init(clientId: String, clientSecret: String, userId: String, bundleId: String?) {
    self.clientId = clientId
    self.clientSecret = clientSecret
    self.userId = userId
    self.bundleId = bundleId
  }

  internal func subjectId(forTokenScope tokenScope: TokenScope) -> String? {
    switch tokenScope {
    case .client:
      return clientId
    case .user:
      return userId
    case .none:
      return nil
    }
  }
}
