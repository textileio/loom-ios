import Foundation

internal struct UserId {
  static private let userIdKey = "SetSDK.userId"

  static var value: String {
    if let id = UserDefaults.standard.string(forKey: UserId.userIdKey) {
      KeychainService.saveUserId(token: id)
      return id
    } else if let id = KeychainService.loadUserId() {
      UserId.userDefaultsSave(userId: id)
      return id
    } else {
      let id = UUID().uuidString
      KeychainService.saveUserId(token: id)
      UserId.userDefaultsSave(userId: id)
      return id
    }
  }

  private static func userDefaultsSave(userId: String) {
    UserDefaults.standard.set(userId, forKey: UserId.userIdKey)
    UserDefaults.standard.synchronize()
  }

  private init() {}
}
