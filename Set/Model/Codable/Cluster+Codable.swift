extension Cluster: Codable {
  enum Keys: String, CodingKey {
    case id
    case count
    case mass
    case median
    case rawMedain
    case neighborId
    case distToNeighbor
    case predictedParent
    case lastUpdate
    case createdAt
    case variance
    case latestPointCovariance
  }

  public convenience init(from decoder: Decoder) throws {
    let container = try decoder.container(keyedBy: Keys.self)
    self.init(
      center: try container.decode([Double].self, forKey: .median),
      createdAt: try container.decode(Date.self, forKey: .createdAt),
      lastUpdate: try container.decode(Date.self, forKey: .lastUpdate),
      mass: try container.decode(Double.self, forKey: .mass),
      id: try container.decode(String.self, forKey: .id)
    )
    count = try container.decode(Int.self, forKey: .count)
    rawMedian = try container.decode([Double].self, forKey: .rawMedain)
    neighborId = try container.decode(String?.self, forKey: .neighborId)
    distToNeighbor = try container.decode(Double.self, forKey: .distToNeighbor)
    predictedParent = try container.decode(String?.self, forKey: .predictedParent)
    variance = try container.decode([Double].self, forKey: .variance)
    latestPointCovariance = try container.decode(Double.self, forKey: .latestPointCovariance)
  }

  public func encode(to encoder: Encoder) throws {
    var container = encoder.container(keyedBy: Keys.self)
    try container.encode(id, forKey: .id)
    try container.encode(count, forKey: .count)
    try container.encode(mass, forKey: .mass)
    try container.encode(median, forKey: .median)
    try container.encode(rawMedian, forKey: .rawMedain)
    try container.encode(neighborId, forKey: .neighborId)
    try container.encode(distToNeighbor, forKey: .distToNeighbor)
    try container.encode(predictedParent, forKey: .predictedParent)
    try container.encode(lastUpdate, forKey: .lastUpdate)
    try container.encode(createdAt, forKey: .createdAt)
    try container.encode(variance, forKey: .variance)
    try container.encode(latestPointCovariance, forKey: .latestPointCovariance)
  }
}
