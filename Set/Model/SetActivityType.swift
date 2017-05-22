public enum SetActivityType: Int {
  case stationary = 0
  case walking = 1
  case running = 2
  case automotive = 3
  case cycling = 4

  var displayString: String {
    switch self {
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
}
