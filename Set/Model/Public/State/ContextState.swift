public struct ContextState: State {
  public let name: String
  public let bounds: Bounds
  public let confidence: Double

  init(name: String = "", bounds: Bounds, confidence: Double) {
    self.name = name
    self.bounds = bounds
    self.confidence = confidence
  }

  static func toDict(_ state: ContextState?) -> [String : Any] {
    var dict: [String : Any] = [:]
    guard let state = state else { return dict }
    dict["\(state.name)"] = true
    dict["\(state.name)Duration"] = state.bounds.duration ?? 0
    return dict
  }
}
