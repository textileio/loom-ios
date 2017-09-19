extension PlaceFrequencyNormality: EncodableEnum {
  static var header: [String] {
    return ["rare", "some", "often"]
  }
  var value: Int {
    switch self {
    case .rare:
      return 0
    case .some:
      return 1
    case .often:
      return 2
    }
  }
}
