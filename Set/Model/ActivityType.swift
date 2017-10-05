internal enum ActivityType: Int {
  case unknown = -1
  case stationary = 0
  case walking = 1
  case running = 2
  case automotive = 3
  case cycling = 4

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
