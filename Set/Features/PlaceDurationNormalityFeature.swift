import Foundation
import RxSwift

/// Categorical feature that encodes if user is at a place longer than normal or not
// TODO: Test to see if using cdf is more appropriate?
internal final class PlaceDurationNormalityFeature: SketchSketchFeatureProducer {
  typealias T = PlaceDurationNormality
  typealias S = Durations
  let source: Durations

  let state: Variable<(PlaceDurationNormality, Feature)?> = Variable(nil)

  let name = "placeDurationNormality"
  let header = PlaceDurationNormality.header

  init(source: Durations) {
    self.source = source
  }

  func produce(input: FeatureProducerInput) -> (PlaceDurationNormality, Feature)? {
    guard
      let place = input.place,
      let histogram = source.find(byAssociation: place.id)
      else { return nil }

    let quantile: Double = histogram.quantiles(0.95) ?? 0.0
    let state: PlaceDurationNormality
    if place.duration > quantile {
      state = .long(place: place)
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
