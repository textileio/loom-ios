import Foundation

internal extension SetSDK {

  func update(deviceToken: String) {
    guard deviceToken != userInfo.deviceToken else {
      return
    }

    apiClient.updateUserInfo(deviceToken: deviceToken)
      .subscribe(onNext: { [weak self] _ in
        guard let `self` = self else { return }
        self.userInfo = self.userInfo.update(deviceToken: deviceToken)
        try? self.storage?.store(object: self.userInfo, withKey: Storage.Keys.userInfo)
      })
      .disposed(by: disposeBag)
  }

  func update(userName: String) {
    guard userName != userInfo.userName else {
      return
    }

    apiClient.updateUserInfo(userName: userName)
      .subscribe(onNext: { [weak self] _ in
        guard let `self` = self else { return }
        self.userInfo = self.userInfo.update(userName: userName)
        try? self.storage?.store(object: self.userInfo, withKey: Storage.Keys.userInfo)
      })
      .disposed(by: disposeBag)
  }

  func update(motionActivityEnabled: Bool) {
    guard motionActivityEnabled != userInfo.motionActivityEnabled else {
      return
    }
    userInfo = userInfo.update(motionActivityEnabled: motionActivityEnabled)
    try? self.storage?.store(object: self.userInfo, withKey: Storage.Keys.userInfo)
  }

  func update(lastSeen: Date) {
    userInfo = userInfo.update(lastSeen: lastSeen)
    try? self.storage?.store(object: self.userInfo, withKey: Storage.Keys.userInfo)
  }
}
