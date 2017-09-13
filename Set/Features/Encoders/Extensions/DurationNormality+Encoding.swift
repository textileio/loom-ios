extension DurationNormality: EncodableEnum {
  static var header: [String] {
    return ["normal", "long"]
  }
  var value: Int { return self.rawValue }
}
