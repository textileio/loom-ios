import Foundation

internal struct Configuration {

  let userId: String
  let bundleId: String?
  let tickGenerator: TickGenerator
  let countryCode: String?
  let network: Network
  let usePersistenceSandbox: Bool
  let resetPersistence: Bool

  var storageScope: String {
    return usePersistenceSandbox ? "sandbox" : "production"
  }

  var syncToServer: Bool {
    return countryCode == "US" && tickGenerator is ProductionTickGenerator
  }

  init(
    userId: String = UserId.value,
    bundleId: String? = Bundle.main.bundleIdentifier,
    tickGenerator: TickGenerator = ProductionTickGenerator(),
    countryCode: String? = Locale.current.regionCode,
    network: Network = Network(),
    usePersistenceSandbox: Bool = false,
    resetPersistence: Bool = false
  ) {
    self.userId = userId
    self.bundleId = bundleId
    self.tickGenerator = tickGenerator
    self.countryCode = countryCode
    self.network = network
    self.usePersistenceSandbox = usePersistenceSandbox
    self.resetPersistence = resetPersistence
  }
}
