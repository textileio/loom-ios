public struct CycleContextState: State {
  public let name: String
  public let bounds: Bounds
  public let confidence: Double
  public let places: [Place]
  public let offsets: [Double]
  public let from: Date

  init(name: String = "", bounds: Bounds, confidence: Double, places: [Place], offsets: [Double], from: Date) {
    self.name = name
    self.bounds = bounds
    self.confidence = confidence
    self.places = places
    self.offsets = offsets
    self.from = from
  }

  static func toDict(_ state: CycleContextState?) -> [String : Any] {
    var dict: [String : Any] = [:]
    guard let state = state else { return dict }
    dict["\(state.name)"] = true
    dict["\(state.name)Duration"] = state.bounds.duration ?? 0
    dict["\(state.name)Confidence"] = state.confidence
    dict["\(state.name)From"] = state.from.timeIntervalSince1970
    for (i, place) in state.places.enumerated() {
      guard let location = place.location else {
        continue
      }
      dict["\(state.name)Location\(i)"] = "\(location.latitude),\(location.longitude)"
      dict["\(state.name)LocationOffset\(i)"] = state.offsets[safe: i] ?? -1
    }
    return dict
  }
}
