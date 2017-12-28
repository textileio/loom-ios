import Foundation

internal struct InternalConfiguration {

  let permissionsManager: PermissionsManager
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
    permissionsManager: PermissionsManager = PermissionsManager(),
    tickGenerator: TickGenerator = ProductionTickGenerator(),
    countryCode: String? = Locale.current.regionCode,
    network: Network = Network(),
    usePersistenceSandbox: Bool = false,
    resetPersistence: Bool = false
  ) {
    self.permissionsManager = permissionsManager
    self.tickGenerator = tickGenerator
    self.countryCode = countryCode
    self.network = network
    self.usePersistenceSandbox = usePersistenceSandbox
    self.resetPersistence = resetPersistence
  }
}
