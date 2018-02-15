import JavaScriptCore

internal extension Loom {

  internal var loomCoreVersion: String {
    return jsRuntime?.value.invokeMethod("version", withArguments: []).toString() ?? "unknown"
  }

  func loadLoom() -> JSContext? {
    let bundle = Bundle(identifier: "io.textile.loom")
      ?? Bundle(identifier: "com.set.app")
      ?? Bundle(identifier: "com.set.app-staging")
      ?? Bundle(identifier: "com.set.app-development")
      ?? Bundle(for: Loom.self)
    var aUrl: URL?
    #if DEBUG
      aUrl = bundle.url(forResource: "loom.es5.pretty", withExtension: "js")
    #else
      aUrl = bundle.url(forResource: "loom.es5.min", withExtension: "js")
    #endif

    guard let url = aUrl,
      let data = try? Data(contentsOf: url),
      let js = String(data: data, encoding: String.Encoding.utf8)
    else {
      return nil
    }

    let context = JSContext()

    // Setup an exception handler
    context?.exceptionHandler = { [weak self] context, exception in
      NSLog("JS Error: \(exception?.description ?? "unknown error")")
      let message = exception?.description ?? "unknown error"
      let dict: [String: Any] = [
        "timestamp": now.iso8601,
        "message": message,
        "loom-core-version": self?.loomCoreVersion ?? "unknown",
        "loom-ios-version": self?.loomIOSVersion ?? "unknown",
        "client-id": self?.credentials?.clientId ?? "unknown",
        "user-id": self?.configuration.userId
      ]
      if let data = try? JSONSerialization.data(withJSONObject: dict, options: []) {
        self?.jsContextErrorsQueue?.enqueue(item: data)
      }
    }

    // Setup a JS -> Swift logger
    let log: @convention(block) (String) -> Void = { input in
      NSLog("JS Log: \(input)")
    }
    context?.setObject(log, forKeyedSubscript: "log" as NSString)

    // Setup persistence method
    let save: @convention(block) (String) -> Void = { [unowned self] input in
      guard let data = input.data(using: .utf8) else {
        return
      }
      self.storage.store(object: data, withKey: Storage.Keys.loomState)

      let notification = Notification(name: .jsStateAvailable, object: input, userInfo: nil)
      NotificationCenter.default.post(notification)
    }
    context?.setObject(save, forKeyedSubscript: "__save" as NSString)

    let stream: @convention(block) (String) -> Void = { [unowned self] input in
      if let data = input.data(using: .utf8) {
        self.persistFeatureSetData(data)
        self.notifyFeatureSetData(data)
      }
    }
    context?.setObject(stream, forKeyedSubscript: "__stream" as NSString)

    // Initialize the JS runtime
    _ = context?.evaluateScript(js)

    return context
  }

  private func persistFeatureSetData(_ input: Data) {
    self.featureSetsQueue?.enqueue(item: input)
  }

  private func notifyFeatureSetData(_ input: Data) {
    if let object = try? JSONSerialization.jsonObject(with: input),
      let dict = object as? [String : Any],
      authorizationState == .authorized
    {
      Loom.featureSetCallback?(dict)
    }
  }
}

extension Notification.Name {
  static let jsStateAvailable = Notification.Name("jsStateAvailable")
}
