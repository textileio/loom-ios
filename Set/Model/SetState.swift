final class SetState {
  /// -1 == unknown, 0 == at known state, 1 == between known state
  var type: Int
  var id: String
  var start: Date
  var end: Date

  var duration: Double {
    get {
      return end.timeIntervalSince1970 - start.timeIntervalSince1970
    }
  }
  
  init(type: Int = -1, id: String = "", start: Date = Date(), end: Date = Date()) {
    self.type = type
    self.id = id
    self.start = start
    self.end = end
  }
}
