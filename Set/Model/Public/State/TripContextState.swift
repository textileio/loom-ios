public struct TripContextState: State, Codable {
  public let name: String
  public let bounds: Bounds
  public let confidence: Double
  public let trip: Trip

  init(name: String = "", bounds: Bounds, confidence: Double, trip: Trip) {
    self.name = name
    self.bounds = bounds
    self.confidence = confidence
    self.trip = trip
  }

  static func toDict(_ state: TripContextState?) -> [String : Any] {
    var dict: [String : Any] = [:]
    guard let state = state else { return dict }
    dict["\(state.name)"] = true
    dict["\(state.name)Duration"] = state.bounds.duration ?? 0
    dict["\(state.name)Confidence"] = state.confidence
    dict["\(state.name)Distance"] = state.trip.distance
    dict["\(state.name)Mode"] = state.trip.mode
    dict["\(state.name)Labels"] = state.trip.labels.joined(separator: ",")
    dict["\(state.name)FromLabels"] = state.trip.start.labels.joined(separator: ",")
    if let location = state.trip.start.location {
      dict["\(state.name)FromLocation"] = "\(location.latitude),\(location.longitude)"
    }
    if let end = state.trip.end {
      dict["\(state.name)ToLabels"] = end.labels.joined(separator: ",")
      if let location = end.location {
        dict["\(state.name)ToLocation"] = "\(location.latitude),\(location.longitude)"
      }
    }
    return dict
  }
}

extension TripContextState: Equatable {
  public static func ==(lhs: TripContextState, rhs: TripContextState) -> Bool {
    return lhs.name == rhs.name
      && lhs.bounds == rhs.bounds
      && lhs.confidence == rhs.confidence
      && lhs.trip == rhs.trip
  }
}
