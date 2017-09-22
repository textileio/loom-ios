import Foundation
import RxSwift

/// Rank of inbound transitions relative to all other places
internal final class RankTotalDurationPercentileFeature: SketchSketchFeatureProducer {
  typealias T = PlaceFrequencyNormality
  typealias S = Durations
  let source: Durations

  let state: Variable<(PlaceFrequencyNormality, Feature)?> = Variable(nil)

  let name = "rankTotalDurationPercentile"
  let header = ["percentile"]

  init(source: Durations) {
    self.source = source
  }

  func produce(input: FeatureProducerInput) -> (PlaceFrequencyNormality, Feature)? {
    guard
      let place = input.place,
      let percentile = source.rankTotalDurationPercentile(forId: place.id, limitTo: 20)
      else { return nil }

    let state: PlaceFrequencyNormality
    if percentile < 0.25 {
      state = .rare(place: place)
    } else if percentile < 0.75 {
      state = .some(place: place)
    } else {
      state = .often(place: place)
    }

    return (
      state,
      toFeature([percentile], date: input.date, association: place.id)
    )
  }

}
