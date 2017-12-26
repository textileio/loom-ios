import Foundation

internal extension SetSDK {

  func update(deviceToken: String) {
    guard deviceToken != userInfo.deviceToken else {
      return
    }
    apiClient.updateUserInfo(deviceToken: deviceToken) { _ in
      self.userInfo = self.userInfo.update(deviceToken: deviceToken)
      try? self.storage?.store(object: self.userInfo, withKey: Storage.Keys.userInfo)
    }
  }

  func update(userName: String) {
    guard userName != userInfo.userName else {
      return
    }
    apiClient.updateUserInfo(userName: userName) { _ in
      self.userInfo = self.userInfo.update(userName: userName)
      try? self.storage?.store(object: self.userInfo, withKey: Storage.Keys.userInfo)
    }
  }

  func update(lastSeen: Date) {
    userInfo = userInfo.update(lastSeen: lastSeen)
    try? self.storage?.store(object: self.userInfo, withKey: Storage.Keys.userInfo)
  }
}
