import Foundation

internal struct UserInfo {
  let deviceToken: String?
  let lastSeen: Date?

  init(deviceToken: String? = nil, lastSeen: Date? = nil) {
    self.deviceToken = deviceToken
    self.lastSeen = lastSeen
  }

  func update(deviceToken: String? = nil, lastSeen: Date? = nil) -> UserInfo {
    return UserInfo(deviceToken: deviceToken ?? self.deviceToken, lastSeen: lastSeen ?? self.lastSeen)
  }

}
