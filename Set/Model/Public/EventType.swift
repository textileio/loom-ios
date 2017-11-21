public enum EventType {
  case start(bounds: Bounds)
  case end(bounds: Bounds)
  case data(bounds: Bounds)

  public var bounds: Bounds {
    switch self {
    case .start(let bounds):
      return bounds
    case .end(let bounds):
      return bounds
    case .data(let bounds):
      return bounds
    }
  }

  var description: String {
    switch self {
    case .start:
      return "start"
    case .end:
      return "end"
    case .data:
      return "data"
    }
  }
}
