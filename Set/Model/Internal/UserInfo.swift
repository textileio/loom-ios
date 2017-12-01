import Foundation

internal struct UserInfo: Codable {
  let deviceToken: String?
  let lastSeen: Date?
  let userName: String?

  init(deviceToken: String? = nil, lastSeen: Date? = nil, userName: String? = nil) {
    self.deviceToken = deviceToken
    self.lastSeen = lastSeen
    self.userName = userName
  }

  func update(deviceToken: String? = nil, lastSeen: Date? = nil, userName: String? = nil) -> UserInfo {
    return UserInfo(
      deviceToken: deviceToken ?? self.deviceToken,
      lastSeen: lastSeen ?? self.lastSeen,
      userName: userName ?? self.userName
    )
  }

}
