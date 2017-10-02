import Foundation
import RxSwift

/// Categorical feature that encodes if a user has arrived earlier, as normal, or later than normal
// TODO: Should probably test this for edge cases that might wraparound?
internal final class ArrivalNormalityFeature: SketchSketchFeatureProducer {
  typealias T = PlaceNormalityFeature.Value
  typealias S = Occurrences
  let source: Occurrences

  let state: Variable<(PlaceNormalityFeature.Value, Feature)?> = Variable(nil)
  var tickId: String?

  let name = "arrivalNormality"
  let header = PlaceNormalityFeature.Value.header

  init(source: Occurrences) {
    self.source = source
  }

  func produce(input: FeatureProducerInput) -> (PlaceNormalityFeature.Value, Feature)? {
    guard
      let place = input.place,
      let histogram = source.find(byAssociation: place.id)
      else { return nil }

    let value: Double = source.valueOf(place.start, inTimeZone: histogram.timeZone)
    let probability: Double = histogram.cdf(value)
    let state: PlaceNormalityFeature.Value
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
      toFeature(vector, date: input.date, association: place.id, tickId: input.tickId)
    )
  }

}
