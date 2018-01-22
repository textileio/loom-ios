import Foundation

internal extension Loom {

  func update(deviceToken: String) {
    guard deviceToken != userInfo.deviceToken else {
      return
    }
    apiClient?.updateUserInfo(deviceToken: deviceToken) { response, error in
      guard error == nil && response?.successfulResponseCode() == true else {
        return
      }
      self.userInfo = self.userInfo.update(deviceToken: deviceToken)
      self.storage.store(object: self.userInfo, withKey: Storage.Keys.userInfo)
    }
  }

  func update(userName: String) {
    guard userName != userInfo.userName else {
      return
    }
    apiClient?.updateUserInfo(userName: userName) { response, error in
      guard error == nil && response?.successfulResponseCode() == true else {
        return
      }
      self.userInfo = self.userInfo.update(userName: userName)
      self.storage.store(object: self.userInfo, withKey: Storage.Keys.userInfo)
    }
  }

  func update(lastSeen: Date) {
    userInfo = userInfo.update(lastSeen: lastSeen)
    self.storage.store(object: self.userInfo, withKey: Storage.Keys.userInfo)
  }
}
