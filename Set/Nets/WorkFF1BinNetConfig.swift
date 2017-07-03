import Foundation
import RxSwift

internal final class WorkFF1BinNetConfig: SetNetConfiguration {
  let name = "work_ff_1bin"
  let header = ["predicted_work"]

  let layers: [Layer] = [
    Dense(units: 6,
          activation: Sigmoid()),
    Dense(units: 6,
          activation: Sigmoid()),
    Dense(units: 1,
          activation: Sigmoid())
  ]
  let optimizer: Optimizer? = nil

  let coreFeatureTypes: [FeatureType] = [.placeRankMassPercentile, .placeRankOutboundTransitionsPercentile, .placeRankInboundTransitionsPercentile, .weekdayOccurrenceProp, .medianDwellTime, .nineToFiveProportion, .elevenToThreeProportion]
  let dynamicFeatureTypes: [(String, Int)] = []
  let columnMasks: [FeatureVectorMask] = []
  let outputVectorSize = 1

  let version = 2
  let capabilities: [SetNetCapability] = [.log]

  func interpret(collection: SetFeatureCollection, output: FeatureVector) -> (association: String?, values: [Double])? {
    guard
      let bin = output.first,
      let placeRankMassPercentile = collection.get(byName: "place_rank_mass_percentile"),
      let placeId = placeRankMassPercentile.association
      else { return nil }

    return (placeId, [bin < 0.95 ? 0: 1])
  }
}
