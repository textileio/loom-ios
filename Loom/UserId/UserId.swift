import Foundation

internal struct UserId {
  static private let userIdKey = "userId"

  static var value: String {
    var userId: String
    if let id = UserDefaults.standard.string(forKey: UserId.userIdKey) {
      KeychainService.saveUserId(token: id)
      userId = id
    } else if let id = KeychainService.loadUserId() {
      UserId.userDefaultsSave(userId: id)
      userId = id
    } else {
      let id = UUID().uuidString
      KeychainService.saveUserId(token: id)
      UserId.userDefaultsSave(userId: id)
      userId = id
    }
    // If the userId is a phone number, create a UUID userId and replace the phone number
    let phoneNumberPattern = "^[0-9]{11}$"
    if userId.range(of: phoneNumberPattern, options: .regularExpression) != nil {
      let id = UUID().uuidString
      KeychainService.saveUserId(token: id)
      UserId.userDefaultsSave(userId: id)
      userId = id
    }
    return userId
  }

  private static func userDefaultsSave(userId: String) {
    UserDefaults.standard.set(userId, forKey: UserId.userIdKey)
    UserDefaults.standard.synchronize()
  }

  private init() {}
}
