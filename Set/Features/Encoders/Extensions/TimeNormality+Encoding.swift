extension TimeNormality: EncodableEnum {
  static var header: [String] {
    return ["early", "normal", "late"]
  }
  var value: Int { return self.rawValue }
}
