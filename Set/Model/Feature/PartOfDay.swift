internal enum PartOfDay: Int {
  case morning
  case afternoon
  case evening
  case night

  static func from(hour: Int) -> PartOfDay {
    if hour < 5 || 21 <= hour {
      return .night
    } else if hour < 12 {
      return .morning
    } else if hour < 17 {
      return .afternoon
    } else {
      return .evening
    }
  }
}
