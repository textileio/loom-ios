internal protocol Provider {
  associatedtype T
  func getLatest(completion: (T?) -> Void)
}
