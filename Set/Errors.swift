public enum SetError: Error {
  case sdkNotInitialized
  case invalidAppToken
  case missingBundleId
  case internalError
  case jsonDecodingError
  case invalidUserIdFormat
}
