extension PartOfDay: EncodableEnum {
  static var header: [String] {
    return ["morning, afternoon, evening, night"]
  }
  var value: Int { return self.rawValue }
}
