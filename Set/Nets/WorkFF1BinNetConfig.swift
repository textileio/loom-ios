import Foundation
import RxSwift

internal struct WorkFF1BinNetConfig: SetNetConfiguration {
  let name = "work_ff_1bin"
  let header = ["predicted_work"]
  let layers = [11, 6]
  let length = 1
  let activateFunction = "sigmoid"
  let learningRate: Float = 0.01
  let coreFeatureTypes: [FeatureType] = [.placeRankMassPercentile, .placeRankOutboundTransitionsPercentile, .placeRankInboundTransitionsPercentile, .weekdayOccurrenceProp, .medianDwellTime, .reachabilityState, .batteryState]
  let dynamicFeatureTypes: [(String, Int)] = []
  let columnMasks: [SetVectorMask] = []
  let startingBiases: [[Float]] = []
  let startingWeights: [[Float]] = []
  let version = 1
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
