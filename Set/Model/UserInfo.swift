import Foundation

internal struct UserInfo {
  let deviceToken: String?
  let lastSeen: Date?
  let motionActivityEnabled: Bool

  init(deviceToken: String? = nil, lastSeen: Date? = nil, motionActivityEnabled: Bool = false) {
    self.deviceToken = deviceToken
    self.lastSeen = lastSeen
    self.motionActivityEnabled = motionActivityEnabled
  }

  func update(deviceToken: String? = nil, lastSeen: Date? = nil, motionActivityEnabled: Bool? = nil) -> UserInfo {
    return UserInfo(deviceToken: deviceToken ?? self.deviceToken, lastSeen: lastSeen ?? self.lastSeen, motionActivityEnabled: motionActivityEnabled ?? self.motionActivityEnabled)
  }

}
