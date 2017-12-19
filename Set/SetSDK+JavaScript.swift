import JavaScriptCore

internal extension SetSDK {

  func loadLoom(completion: @escaping (JSContext?) -> Void) {
    let bundle = Bundle(identifier: "gl.set.Set")
      ?? Bundle(identifier: "com.set.app")
      ?? Bundle(identifier: "com.set.app-staging")
      ?? Bundle(identifier: "com.set.app-development")
      ?? Bundle(for: SetSDK.self)
    var aUrl: URL?
    #if DEBUG
      aUrl = bundle.url(forResource: "loom.es5.pretty", withExtension: "js")
    #else
      aUrl = bundle.url(forResource: "loom.es5.min", withExtension: "js")
    #endif

    guard let url = aUrl else {
      completion(nil)
      return
    }

    URLSession.shared.dataTask(with: url) { [unowned self] data, _, _ in
      guard let data = data,
            let js = String(data: data, encoding: String.Encoding.utf8) else {
        completion(nil)
        return
      }
      self.context = JSContext()

      // Setup an exception handler
      self.context?.exceptionHandler = { context, exception in
        NSLog("JS Error: \(exception?.description ?? "unknown error")")
      }

      // Setup a JS -> Swift logger
      let log: @convention(block) (String) -> Void = { input in
        NSLog("JS Log: \(input)")
      }
      self.context?.setObject(log, forKeyedSubscript: "log" as NSString)

      // Setup persistence method
      let save: @convention(block) (String) -> Void = { [unowned self] input in
        guard let data = input.data(using: .utf8) else {
          return
        }
        try? self.storage?.store(object: data, withKey: Storage.Keys.loomState)
        let parsedState = try? JSONSerialization.jsonObject(with: data, options: [])
        let state: [String : Any]? = parsedState as? [String : Any]
        print(state)
      }
      self.context?.setObject(save, forKeyedSubscript: "__save" as NSString)

      // Initialize the JS runtime
      _ = self.context?.evaluateScript(js)

      completion(self.context)
    }.resume()
  }
}
