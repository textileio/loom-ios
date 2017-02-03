final class SetTransitionState {
  /// -1 == unknown, 0 == at known state, 1 == between known state
  enum StateType: Int {
    case unknown = -1
    case known = 0
    case between = 1
  }
  
  var type: StateType
  var id: String?
  var start: Date
  var end: Date

  var duration: Double {
    get {
      return end.timeIntervalSince1970 - start.timeIntervalSince1970
    }
  }
  
  init(type: StateType = .unknown, id: String? = nil, start: Date = Date(), end: Date = Date()) {
    self.type = type
    self.id = id
    self.start = start
    self.end = end
  }
}
