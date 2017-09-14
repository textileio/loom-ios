import Foundation
import RxSwift

/// Rank of outbound transitions relative to all other places
internal class PlaceRankOutboundTransitionsPercentileFeature: FeatureProducer, Consumer {
  typealias E = Double
  typealias I = Dwell

  let state: Variable<Double?> = Variable(nil)
  let input: Variable<Dwell?> = Variable(nil)
  let output: Variable<Feature?> = Variable(nil)

  var name = "placeRankOutboundTransitionsPercentile"
  var header = ["percentile"]

  func produce(atDate date: Date = now) -> (Double, Feature)? {
    guard
      let input = input.value,
      let state = SetSDK.instance.transitionsSketch.rankOutboundPercentile(forPlaceId: input.id)
      else { return nil }

    return (
      state,
      Feature(name: name, created: now, header: header, vector: [state], version: version, association: input.id)
    )
  }

}
