public enum SetActivityType: Int, EncodableEnum {
  case unknown = -1
  case stationary = 0
  case walking = 1
  case running = 2
  case automotive = 3
  case cycling = 4

  var displayString: String {
    switch self {
    case .unknown:
      return "unknown"
    case .stationary:
      return "stationary"
    case .walking:
      return "walking"
    case .running:
      return "running"
    case .automotive:
      return "auto"
    case .cycling:
      return "cycling"
    }
  }

  var length: Int { return 5 }
  var value: Int { return self.rawValue }
}
