public struct Trip: Codable {
  public let id: String
  public let start: Place
  public let end: Place?
  public let distance: Double
  public let mode: TripMode
  public let labels: [String]

  init(id: String, start: Place, end: Place? = nil, distance: Double, mode: TripMode, labels: [String] = []) {
    self.id = id
    self.start = start
    self.end = end
    self.distance = distance
    self.mode = mode
    self.labels = labels
  }
}

extension Trip: Equatable {
  public static func ==(lhs: Trip, rhs: Trip) -> Bool {
    return lhs.id == rhs.id
      && lhs.start == rhs.start
      && lhs.end == rhs.end
      && lhs.distance == rhs.distance
      && lhs.mode == rhs.mode
      && lhs.labels == rhs.labels
  }
}
