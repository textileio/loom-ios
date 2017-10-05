extension WifiLocationState.WifiState: EncodableEnum {
  static var header: [String] {
    return ["place", "trip", "unknown"]
  }
  var value: Int {
    switch self {
    case .place:
      return 0
    case .trip:
      return 1
    case .unknown:
      return 2
    }
  }
}
