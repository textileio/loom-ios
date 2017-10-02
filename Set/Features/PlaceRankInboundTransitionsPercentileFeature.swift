import Foundation
import RxSwift

/// Rank of inbound transitions relative to all other places
internal final class PlaceRankInboundTransitionsPercentileFeature: SketchFeatureProducer {
  typealias T = Double
  typealias S = Transitions
  let source: Transitions

  let state: Variable<(Double, Feature)?> = Variable(nil)
  var tickId: String?

  let name = "placeRankInboundTransitionsPercentile"
  let header = ["percentile"]

  init(source: Transitions) {
    self.source = source
  }

  func produce(input: FeatureProducerInput) -> (Double, Feature)? {
    guard
      let place = input.place,
      let state = source.rankInboundPercentile(forPlaceId: place.id, limitTo: 20)
      else { return nil }

    return (
      state,
      toFeature([state], date: input.date, association: place.id, tickId: input.tickId)
    )
  }

}
