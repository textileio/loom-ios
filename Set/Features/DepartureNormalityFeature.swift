import Foundation
import RxSwift

/// Categorical feature that encodes if a user has departed earlier, as normal, or later than normal
// TODO: Should probably test this for edge cases that might wraparound?
internal final class DepartureNormalityFeature: SketchSketchFeatureProducer {
  typealias T = PlaceTimeNormality
  typealias S = Occurrences
  let source: Occurrences

  let state: Variable<(PlaceTimeNormality, Feature)?> = Variable(nil)

  var name = "departureNormality"
  var header = PlaceTimeNormality.header

  init(source: Occurrences) {
    self.source = source
  }

  func produce(input: FeatureProducerInput) -> (PlaceTimeNormality, Feature)? {
    guard
      let place = input.place,
      let histogram = source.find(byAssociation: place.id)
      else { return nil }

    let value: Double = source.valueOf(input.date, inTimeZone: histogram.timeZone)
    let probability: Double = histogram.cdf(value)
    let state: PlaceTimeNormality
    if probability <= 0.05 {
      state = .early(place: place)
    } else if probability >= 0.95 {
      state = .late(place: place)
    } else {
      state = .normal(place: place)
    }
    let vector: [Double] = state.encode()

    return (
      state,
      toFeature(vector, date: input.date, association: place.id)
    )
  }

}
