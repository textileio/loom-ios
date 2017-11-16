internal protocol TickGenerator {
  var instance: SetSDK { get }
  func generate(type: TickType, completion: @escaping (Tick?) -> Void)
}
