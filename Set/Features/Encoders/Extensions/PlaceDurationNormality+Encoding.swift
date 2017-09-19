extension PlaceDurationNormality: EncodableEnum {
  static var header: [String] {
    return ["normal", "long"]
  }
  var value: Int {
    switch self {
    case .normal:
      return 0
    case .long:
      return 1
    }
  }
}
