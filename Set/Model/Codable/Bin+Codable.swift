extension LinearBin: Codable {

  enum Keys: String, CodingKey {
    case id
    case parentId
    case count
    case center
    case bucketId
  }

  public convenience init(from decoder: Decoder) throws {
    let container = try decoder.container(keyedBy: Keys.self)
    self.init(
      center: try container.decode(Double.self, forKey: .center),
      count: try container.decode(Int.self, forKey: .count),
      parentId: try container.decode(String.self, forKey: .parentId),
      id: try container.decode(String.self, forKey: .id)
    )
    bucketId = try container.decode(String.self, forKey: .bucketId)
  }

  public func encode(to encoder: Encoder) throws {
    var container = encoder.container(keyedBy: Keys.self)
    try container.encode(id, forKey: .id)
    try container.encode(parentId, forKey: .parentId)
    try container.encode(count, forKey: .count)
    try container.encode(center, forKey: .center)
    try container.encode(bucketId, forKey: .bucketId)
  }

}
