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
      let id = UUID().uuidString.lowercased()
      KeychainService.saveUserId(token: id)
      UserId.userDefaultsSave(userId: id)
      userId = id
    }
    // If the userId is not a UUID, create a UUID userId and replace the old id
    let uuidPattern = "^[0-9A-Za-z]{8}-[0-9A-Za-z]{4}-[0-9A-Za-z]{4}-[0-9A-Za-z]{4}-[0-9A-Za-z]{12}$"
    if userId.range(of: uuidPattern, options: .regularExpression) == nil {
      let id = UUID().uuidString.lowercased()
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
