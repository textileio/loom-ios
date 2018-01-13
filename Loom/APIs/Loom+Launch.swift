public extension Loom {

  public static func initialize() {
    _ = Loom.instance
  }

  /**
   Authorize Loom

   - parameter configuration: a Configuration settings object
   - parameter completion: startup callback

   Example:

       Loom.authorize(with: configuration, completion: completionHandler)
   */
  public static func authorize(with configuration: Credentials, completion: @escaping (LoomError?) -> Void) {
    Loom.instance.authorize(with: configuration, completion: completion)
  }
}
