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
        self.realmMapper.write(self.userInfo)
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
        self.realmMapper.write(self.userInfo)
      })
      .disposed(by: disposeBag)
  }

  func update(motionActivityEnabled: Bool) {
    guard motionActivityEnabled != userInfo.motionActivityEnabled else {
      return
    }
    userInfo = userInfo.update(motionActivityEnabled: motionActivityEnabled)
    realmMapper.write(userInfo)
  }

  func update(lastSeen: Date) {
    userInfo = userInfo.update(lastSeen: lastSeen)
    realmMapper.write(userInfo)
  }
}
