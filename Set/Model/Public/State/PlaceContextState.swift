public struct PlaceContextState: State, Codable {
  public let name: String
  public let bounds: Bounds
  public let confidence: Double
  public let place: Place

  init(name: String = "", bounds: Bounds, confidence: Double, place: Place) {
    self.name = name
    self.bounds = bounds
    self.confidence = confidence
    self.place = place
  }

  static func toDict(_ state: PlaceContextState?) -> [String : Any] {
    var dict: [String : Any] = [:]
    guard let state = state else { return dict }
    dict["\(state.name)"] = true
    dict["\(state.name)Duration"] = state.bounds.duration ?? 0
    dict["\(state.name)Confidence"] = state.confidence
    dict["\(state.name)Labels"] = state.place.labels.joined(separator: ",")
    if let location = state.place.location {
      dict["\(state.name)Location"] = "\(location.latitude),\(location.longitude)"
    }
    return dict
  }
}

extension PlaceContextState: Equatable {
  public static func ==(lhs: PlaceContextState, rhs: PlaceContextState) -> Bool {
    return lhs.name == rhs.name
      && lhs.bounds == rhs.bounds
      && lhs.confidence == rhs.confidence
      && lhs.place == rhs.place
  }
}
