import Foundation
import RxSwift

internal class WorkFF1BinNetConfig: SetNetConfiguration {
  let name = "work_ff_1bin"
  let header = ["predicted_work"]
  let layers: [SetNetLayerConfiguration] = []
  let optimizer: SGD? = nil
  let coreFeatureTypes: [FeatureType] = [.placeRankMassPercentile, .placeRankOutboundTransitionsPercentile, .placeRankInboundTransitionsPercentile, .weekdayOccurrenceProp, .medianDwellTime, .reachabilityState, .batteryState]
  let dynamicFeatureTypes: [(String, Int)] = []
  let columnMasks: [FeatureVectorMask] = []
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
