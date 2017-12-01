extension GPSLocationState.State: Codable {
  enum Keys: String, CodingKey {
    case type
    case begin
    case cluster
    case summary
  }

  enum Types: String, Codable {
    case place
    case trip
    case unknown
  }

  init(from decoder: Decoder) throws {
    let container = try decoder.container(keyedBy: Keys.self)
    let type = try container.decode(Types.self, forKey: .type)
    switch type {
    case .place:
      self = .place(
        cluster: try container.decode(Cluster.self, forKey: .cluster),
        begin: try container.decode(Date.self, forKey: .begin),
        tripSummary: try container.decode(GPSTripSummary?.self, forKey: .summary)
      )
    case .trip:
      self = .trip(
        begin: try container.decode(Date.self, forKey: .begin),
        from: try container.decode(Cluster.self, forKey: .cluster),
        dwellSummary: try container.decode(GPSDwellSummary?.self, forKey: .summary)
      )
    case .unknown:
      self = .unknown
    }
  }

  func encode(to encoder: Encoder) throws {
    var container = encoder.container(keyedBy: Keys.self)
    switch self {
    case .place(let cluster, let begin, let tripSummary):
      try container.encode(Types.place, forKey: .type)
      try container.encode(cluster, forKey: .cluster)
      try container.encode(begin, forKey: .begin)
      try container.encode(tripSummary, forKey: .summary)
    case .trip(let begin, let from, let dwellSummary):
      try container.encode(Types.trip, forKey: .type)
      try container.encode(begin, forKey: .begin)
      try container.encode(from, forKey: .cluster)
      try container.encode(dwellSummary, forKey: .summary)
    case .unknown:
      try container.encode(Types.unknown, forKey: .type)
    }
  }
}
