import Foundation
import RxSwift

/// Categorical feature that encodes if a user has departed earlier, as normal, or later than normal
// TODO: Should probably test this for edge cases that might wraparound?
internal final class DepartureNormalityFeature: SketchSketchFeatureProducer {
  typealias T = TripTimeNormality
  typealias S = Occurrences
  let source: Occurrences

  let state: Variable<(TripTimeNormality, Feature)?> = Variable(nil)

  let name = "departureNormality"
  let header = TripTimeNormality.header

  init(source: Occurrences) {
    self.source = source
  }

  func produce(input: FeatureProducerInput) -> (TripTimeNormality, Feature)? {
    guard
      let trip = input.trip,
      let histogram = source.find(byAssociation: trip.startId)
      else { return nil }

    let value: Double = source.valueOf(input.date, inTimeZone: histogram.timeZone)
    let probability: Double = histogram.cdf(value)
    let state: TripTimeNormality
    if probability <= 0.05 {
      state = .early(trip: trip)
    } else if probability >= 0.95 {
      state = .late(trip: trip)
    } else {
      state = .normal(trip: trip)
    }
    let vector: [Double] = state.encode()

    return (
      state,
      toFeature(vector, date: input.date, association: trip.startId)
    )
  }

}
