import Foundation

public struct Configuration {
  public let clientId: String
  public let clientSecret: String
  internal let userId: String
  internal let bundleId: String?
  internal let countryCode: String?
  internal let network: Network
  internal let usePersistenceSandbox: Bool
  internal let resetPersistence: Bool

  internal var storageScope: String {
    return usePersistenceSandbox ? "sandbox" : "production"
  }

  public init(clientId: String, clientSecret: String, shareUserData: Bool = false) {
    let userId = UserId.value
    let bundleId = Bundle.main.bundleIdentifier
    let countryCode = Locale.current.regionCode
    self.init(
      clientId: clientId,
      clientSecret: clientSecret,
      userId: userId,
      bundleId: bundleId,
      countryCode: countryCode,
      network: Network(),
      usePersistenceSandbox: false,
      resetPersistence: false
    )
  }

  internal init(clientId: String,
                clientSecret: String,
                userId: String,
                bundleId: String?,
                countryCode: String?,
                network: Network,
                usePersistenceSandbox: Bool = false,
                resetPersistence: Bool = false) {
    self.clientId = clientId
    self.clientSecret = clientSecret
    self.userId = userId
    self.bundleId = bundleId
    self.countryCode = countryCode
    self.network = network
    self.usePersistenceSandbox = usePersistenceSandbox
    self.resetPersistence = resetPersistence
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
