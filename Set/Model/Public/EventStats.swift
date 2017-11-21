public struct EventStats {
  public let label: String?
  public let first: Date?
  public let last: Date?
  public let total: Int

  init(label: String, total: Int = 0, first: Date? = nil, last: Date? = nil) {
    self.label = label
    self.first = first
    self.last = last
    self.total = total
  }
}
