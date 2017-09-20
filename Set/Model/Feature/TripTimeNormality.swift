internal enum TripTimeNormality: CurrentTripProvider {
  case early(trip: CurrentTrip)
  case normal(trip: CurrentTrip)
  case late(trip: CurrentTrip)

  var trip: CurrentTrip {
    switch self {
    case .early(let trip):
      return trip
    case .normal(let trip):
      return trip
    case .late(let trip):
      return trip
    }
  }
}
