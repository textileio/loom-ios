import Foundation

public struct SetTransitionState {

  public let id: String?
  public let start: Date
  public var end: Date
  public let offset: Int

  public var duration: Double {
    return round(end.timeIntervalSince(start))
  }
  
  func update(id newId: String?) -> SetTransitionState {
    return SetTransitionState(id: newId, start: start, end: end, offset: offset)
  }

  func update(start newStart: Date) -> SetTransitionState {
    return SetTransitionState(id: id, start: newStart, end: end, offset: offset)
  }

  func extend(end newEnd: Date) -> SetTransitionState {
    return SetTransitionState(id: id, start: start, end: max(end, newEnd), offset: offset)
  }
  
  init(id: String? = nil, start: Date = Date(), end: Date = Date(), offset: Int = TimeZone.current.secondsFromGMT()) {
    self.id = id
    self.start = start
    self.end = end
    self.offset = offset
  }

  init(place: Cluster) {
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
