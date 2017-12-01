extension Histogram.ContainerType: Codable {}

extension Histogram: Codable {

  enum Keys: String, CodingKey {
    case bins
    case domainMin
    case domainMax
    case timeZone
    case id
    case association
    case kmax
    case isWeighted
    case isGrowable
    case containerType
  }

  public convenience init(from decoder: Decoder) throws {
    let container = try decoder.container(keyedBy: Keys.self)
    self.init(
      id: try container.decode(String.self, forKey: .id),
      association: try container.decode(String?.self, forKey: .association),
      kmax: try container.decode(Int.self, forKey: .kmax),
      isWeighted: try container.decode(Bool.self, forKey: .isWeighted),
      isGrowable: try container.decode(Bool.self, forKey: .isGrowable),
      bins: try container.decode([LinearBin].self, forKey: .bins),
      type: try container.decode(Histogram.ContainerType.self, forKey: .containerType)
    )
    domainMin = try container.decode(Double.self, forKey: .domainMin)
    domainMax = try container.decode(Double.self, forKey: .domainMax)
    timeZone = try container.decode(TimeZone.self, forKey: .timeZone)
  }

  public func encode(to encoder: Encoder) throws {
    var container = encoder.container(keyedBy: Keys.self)
    try container.encode(bins, forKey: .bins)
    try container.encode(domainMin, forKey: .domainMin)
    try container.encode(domainMax, forKey: .domainMax)
    try container.encode(timeZone, forKey: .timeZone)
    try container.encode(id, forKey: .id)
    try container.encode(association, forKey: .association)
    try container.encode(kmax, forKey: .kmax)
    try container.encode(isWeighted, forKey: .isWeighted)
    try container.encode(isGrowable, forKey: .isGrowable)
    try container.encode(type, forKey: .containerType)
  }

}
