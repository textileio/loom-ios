public struct Configuration {
  public let clientId: String
  public let clientSecret: String
  public let shareUserData: Bool
  internal let userId: String
  internal let bundleId: String?
  internal let countryCode: String?
  internal let tickGenerator: TickGenerator
  internal let network: Network
  internal let usePersistence: Bool
  internal let inMemoryRealm: Bool
  internal let resetPersistence: Bool
  internal var syncToServer: Bool {
    return shareUserData && countryCode == "US" && tickGenerator is ProductionTickGenerator
  }

  public init(clientId: String, clientSecret: String, shareUserData: Bool = false) {
    let userId = UserId.value
    let bundleId = Bundle.main.bundleIdentifier
    let countryCode = Locale.current.regionCode
    self.init(
      clientId: clientId,
      clientSecret: clientSecret,
      userId: userId,
      shareUserData: shareUserData,
      bundleId: bundleId,
      countryCode: countryCode,
      tickGenerator: ProductionTickGenerator(),
      network: Network(),
      usePersistence: true,
      inMemoryRealm: false,
      resetPersistence: false
    )
  }

  internal init(clientId: String,
                clientSecret: String,
                userId: String,
                shareUserData: Bool = false,
                bundleId: String?,
                countryCode: String?,
                tickGenerator: TickGenerator,
                network: Network,
                usePersistence: Bool = true,
                inMemoryRealm: Bool = false,
                resetPersistence: Bool = false) {
    self.clientId = clientId
    self.clientSecret = clientSecret
    self.userId = userId
    self.shareUserData = shareUserData
    self.bundleId = bundleId
    self.countryCode = countryCode
    self.tickGenerator = tickGenerator
    self.network = network
    self.usePersistence = usePersistence
    self.inMemoryRealm = inMemoryRealm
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
