import Foundation

public extension SetSDK {
  public static func set(userName: String) {
    SetSDK.instance.userName.value = userName
  }
}
