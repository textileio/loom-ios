import Foundation

internal final class TokenData {

  static private(set) var instance: TokenData!

  private var clientToken: Token?
  private var userToken: Token?

  private let storage: Storage?

  static func initialize(storage: Storage?) {
    instance = TokenData(storage: storage)
  }

  func tokenForScope(_ tokenScope: TokenScope) -> Token? {
    return storage?.retrieveObject(forKey: tokenScope)
  }

  func set(token: Token) throws {
    guard token.scope != .none else { return }
    try storage?.store(object: token, withKey: token.scope)
  }

  func clearTokenForScope(_ scope: TokenScope) throws {
    let token: Token? = nil
    try storage?.store(object: token, withKey: scope)
  }

  func clearAllTokens() throws {
    try clearTokenForScope(.client)
    try clearTokenForScope(.user)
  }

  private init(storage: Storage?) {
    self.storage = storage
  }
}
