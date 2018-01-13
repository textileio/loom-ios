import Foundation

internal final class TokenData {

  static private(set) var instance: TokenData!

  private var clientToken: Token?
  private var userToken: Token?

  private let storage: Storage

  static func initialize(storage: Storage) {
    instance = TokenData(storage: storage)
  }

  func tokenForScope(_ tokenScope: TokenScope) -> Token? {
    return storage.retrieveObject(forKey: tokenScope)
  }

  func set(token: Token) {
    guard token.scope != .none else { return }
    storage.store(object: token, withKey: token.scope)
  }

  func clearTokenForScope(_ scope: TokenScope) {
    let token: Token? = nil
    storage.store(object: token, withKey: scope)
  }

  func clearAllTokens() {
    clearTokenForScope(.client)
    clearTokenForScope(.user)
  }

  private init(storage: Storage) {
    self.storage = storage
  }
}
