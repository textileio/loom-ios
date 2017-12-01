public enum TripType: String, Codable {
  case any
  case walking
  case running
  case cycling
  case automotive
}

extension TripType: Equatable { }
