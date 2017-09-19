extension PlaceTimeNormality: EncodableEnum {
  static var header: [String] {
    return ["early", "normal", "late"]
  }
  var value: Int {
    switch self {
    case .early:
      return 0
    case .normal:
      return 1
    case .late:
      return 2
    }
  }
}
