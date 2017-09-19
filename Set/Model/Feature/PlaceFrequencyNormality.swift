internal enum PlaceFrequencyNormality: CurrentPlaceProvider {
  case rare(place: CurrentPlace)
  case some(place: CurrentPlace)
  case often(place: CurrentPlace)

  var place: CurrentPlace {
    switch self {
    case .rare(let place):
      return place
    case .some(let place):
      return place
    case .often(let place):
      return place
    }
  }
}
