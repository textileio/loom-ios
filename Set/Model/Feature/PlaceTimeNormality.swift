internal enum PlaceTimeNormality: CurrentPlaceProvider {
  case early(place: CurrentPlace)
  case normal(place: CurrentPlace)
  case late(place: CurrentPlace)

  var place: CurrentPlace {
    switch self {
    case .early(let place):
      return place
    case .normal(let place):
      return place
    case .late(let place):
      return place
    }
  }
}
