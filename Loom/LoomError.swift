public enum LoomError: Error {
  case authorizationAlreadyInProcess
  case sdkAlreadyRunning
  case sdkNotInitialized
  case invalidAppToken
  case missingBundleId
  case internalError
  case jsonDecodingError
  case error(error: Error)
}
