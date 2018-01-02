import Foundation

internal enum TokenScope: String, Codable {
  case none
  case client
  case user
}

internal struct Token: Codable {
  let accessToken: String
  let accessTokenExpiration: Date
  let refreshToken: String
  let refreshTokenExpiration: Date
  let subjectId: String
  let scope: TokenScope

  func isValidForSubjectId(_ subjectId: String) -> Bool {
    return subjectId == self.subjectId && accessTokenExpiration.compare(now) == .orderedDescending
  }
}
