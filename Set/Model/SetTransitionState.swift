import Foundation

public struct SetTransitionState {
  /// -1 == unknown, 0 == at known state, 1 == between known state
  public enum StateType: Int {
    case unknown = -1
    case known = 0
    case between = 1
    case uncertain = 2
    
    public var displayName: String {
      switch self {
      case .unknown:
        return "Unknown"
      case .known:
        return "Known"
      case .between:
        return "Between"
      case .uncertain:
        return "Uncertain"
      }
    }
  }

  public let type: StateType
  public let id: String?
  public let start: Date
  public var end: Date
  public let offset: Int

  public var duration: Double {
    return round(end.timeIntervalSince(start))
  }
  
  public func update(id newId: String?) -> SetTransitionState {
    return SetTransitionState(type: type, id: newId, start: start, end: end, offset: offset)
  }

  public func update(type newType: StateType) -> SetTransitionState {
    return SetTransitionState(type: newType, id: id, start: start, end: end, offset: offset)
  }

  public func update(start newStart: Date) -> SetTransitionState {
    return SetTransitionState(type: type, id: id, start: newStart, end: end, offset: offset)
  }

  public func extend(end newEnd: Date) -> SetTransitionState {
    return SetTransitionState(type: type, id: id, start: start, end: max(end, newEnd), offset: offset)
  }
  
  init(type: StateType = .unknown, id: String? = nil, start: Date = Date(), end: Date = Date(), offset: Int = TimeZone.current.secondsFromGMT()) {
    self.type = type
    self.id = id
    self.start = start
    self.end = end
    self.offset = offset
  }

  init(place: Place) {
    let stateType: StateType = place.predictedParent != nil ? .known : .between
    type = stateType
    id = place.predictedParent
    start = place.lastUpdate
    end = place.lastUpdate
    offset = TimeZone.current.secondsFromGMT()
  }
}

public struct SetBooleanStatus {
  public let id: String
  public var status: Bool
  init(id: String, status: Bool) {
    self.id = id
    self.status = status
  }
}
