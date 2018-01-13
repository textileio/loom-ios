internal protocol Provider {
  associatedtype T
  func getLatest(completion: @escaping (T?) -> Void)
}
