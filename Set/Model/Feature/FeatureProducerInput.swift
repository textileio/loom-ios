import Foundation

internal struct FeatureProducerInput {
  let date: Date
  let place: CurrentPlace?

  init(date: Date, place: CurrentPlace? = nil) {
    self.date = date
    self.place = place
  }

}
