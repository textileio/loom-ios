public enum ActivityType: Int, CustomStringConvertible, EncodableEnum {
  case unknown = -1
  case stationary = 0
  case walking = 1
  case running = 2
  case automotive = 3
  case cycling = 4

  public var description: String {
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

  static func from(int: Int) -> ActivityType {
    switch int {
    case 0: return .stationary
    case 1: return .walking
    case 2: return .running
    case 3: return .automotive
    case 4: return .cycling
    default: return .unknown
    }
  }
}
