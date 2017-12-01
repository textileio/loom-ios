import Foundation

internal struct UserInfo: Codable {
  let deviceToken: String?
  let lastSeen: Date?
  let motionActivityEnabled: Bool
  let userName: String?

  init(deviceToken: String? = nil, lastSeen: Date? = nil, motionActivityEnabled: Bool = false, userName: String? = nil) {
    self.deviceToken = deviceToken
    self.lastSeen = lastSeen
    self.motionActivityEnabled = motionActivityEnabled
    self.userName = userName
  }

  func update(deviceToken: String? = nil, lastSeen: Date? = nil, motionActivityEnabled: Bool? = nil, userName: String? = nil) -> UserInfo {
    return UserInfo(deviceToken: deviceToken ?? self.deviceToken, lastSeen: lastSeen ?? self.lastSeen, motionActivityEnabled: motionActivityEnabled ?? self.motionActivityEnabled, userName: userName ?? self.userName)
  }

}
