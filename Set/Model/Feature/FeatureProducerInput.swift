import Foundation

internal struct FeatureProducerInput {
  let date: Date
  let place: CurrentPlace?
  let trip: CurrentTrip?

  init(date: Date, place: CurrentPlace? = nil, trip: CurrentTrip? = nil) {
    self.date = date
    self.place = place
    self.trip = trip
  }

}
