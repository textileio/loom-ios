public extension SetSDK {

  public static func initialize() {
    _ = SetSDK.instance
  }

  /**
   Authorize the SetSDK

   - parameter configuration: a Configuration settings object
   - parameter completion: startup callback

   Example:

       SetSDK.authorize(with: configuration, completion: completionHandler)
   */
  public static func authorize(with configuration: Configuration, completion: @escaping (SetError?) -> Void) {
    SetSDK.instance.authorize(with: configuration, completion: completion)
  }
}
