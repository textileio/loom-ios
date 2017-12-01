public enum TripMode: String, Codable {
  case unknown
  case walking
  case running
  case cycling
  case automotive

  static func from(string: String) -> TripMode {
    switch string {
    case "walking": return .walking
    case "running": return .running
    case "cycling": return .cycling
    case "automotive": return .automotive
    default: return .unknown
    }
  }
}
