extension PartOfDay: CustomStringConvertible, EncodableEnum {
  public var description: String {
    switch self {
    case .morning:
      return "morning"
    case .afternoon:
      return "afternoon"
    case .evening:
      return "evening"
    case .night:
      return "night"
    }
  }
  static var header: [String] {
    return [
      PartOfDay.morning.description,
      PartOfDay.afternoon.description,
      PartOfDay.evening.description,
      PartOfDay.night.description
    ]
  }
  var value: Int { return self.rawValue }
}
