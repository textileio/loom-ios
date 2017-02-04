public struct SetTransitionState {
  /// -1 == unknown, 0 == at known state, 1 == between known state
  public enum StateType: Int {
    case unknown = -1
    case known = 0
    case between = 1
    
    public var displayName: String {
      switch self {
      case .unknown:
        return "Unknown"
      case .known:
        return "Known"
      case .between:
        return "Between"
      }
    }
  }
  
  public let type: StateType
  public let id: String?
  public let start: Date
  public let end: Date

  public var duration: Double {
    get {
      return end.timeIntervalSince1970 - start.timeIntervalSince1970
    }
  }
  
  public func update(id: String?) -> SetTransitionState {
    return SetTransitionState(type: type, id: id, start: start, end: end)
  }
  
  public func extend(end newEnd: Date) -> SetTransitionState {
    return SetTransitionState(type: type, id: id, start: start, end: newEnd)
  }
  
  init(type: StateType = .unknown, id: String? = nil, start: Date = Date(), end: Date = Date()) {
    self.type = type
    self.id = id
    self.start = start
    self.end = end
  }
}
