internal protocol TickGenerator {
  func generate(type: TickType, completion: @escaping (Tick?) -> Void)
}
