public enum SetError: Error {
  case sdkNotInitialized
  case invalidAppToken
  case internalError
  case jsonDecodingError
  case invalidUserIdFormat
}
