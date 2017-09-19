internal enum PlaceDurationNormality: CurrentPlaceProvider {
  case normal(place: CurrentPlace)
  case long(place: CurrentPlace)

  var place: CurrentPlace {
    switch self {
    case .normal(let place):
      return place
    case .long(let place):
      return place
    }
  }
}
