extension WifiLocationState.WifiState: Codable {

  enum Keys: String, CodingKey {
    case begin
    case location
    case summary
    case type
  }

  init(from decoder: Decoder) throws {
    let container = try decoder.container(keyedBy: Keys.self)
    let type = try container.decode(String.self, forKey: .type)
    switch type {
    case "place":
      self = .place(
        location: try container.decode(WifiLocation.self, forKey: .location),
        begin: try container.decode(Date.self, forKey: .begin),
        tripSummary: try container.decode(WifiTripSummary?.self, forKey: .summary)
      )
    case "trip":
      self = .trip(
        begin: try container.decode(Date.self, forKey: .begin),
        from: try container.decode(WifiLocation.self, forKey: .location),
        dwellSummary: try container.decode(WifiDwellSummary?.self, forKey: .summary)
      )
    case "unknown":
      self = .unknown
    default:
      throw SetError.jsonDecodingError
    }
  }

  func encode(to encoder: Encoder) throws {
    var container = encoder.container(keyedBy: Keys.self)
    switch self {
    case .place(let location, let begin, let tripSummary):
      try container.encode(location, forKey: .location)
      try container.encode(begin, forKey: .begin)
      try container.encode(tripSummary, forKey: .summary)
      try container.encode("place", forKey: .type)
    case .trip(let begin, let from, let dwellSummary):
      try container.encode(from, forKey: .location)
      try container.encode(begin, forKey: .begin)
      try container.encode(dwellSummary, forKey: .summary)
      try container.encode("trip", forKey: .type)
    case .unknown:
      try container.encode("unknown", forKey: .type)
    }
  }
}
