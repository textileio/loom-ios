import Foundation
import RxSwift

internal final class HomeFF1BinNetConfig: SetNetConfiguration {
  let name = "home_ff_1bin"
  let header = ["predicted_homish"]

  let layers: [Layer] = [
    Dense(
      units: 72,
      activation: ReLU(),
      kernelInitializer: External(
        external: Matrix<Double>(
          rows: 11,
          columns: 72,
          elements: HomeFF1BinNetNeuronProperties.layer1Weights
        )
      ),
      biasInitializer: External(
        external: Matrix<Double>(
          rows: 1,
          columns: 72,
          elements: HomeFF1BinNetNeuronProperties.layer1Biases
        )
      )
    ),
    Dense(
      units: 30,
      activation: ReLU(),
      kernelInitializer: External(
        external: Matrix<Double>(
          rows: 73,
          columns: 30,
          elements: HomeFF1BinNetNeuronProperties.layer2Weights
        )
      ),
      biasInitializer: External(
        external: Matrix<Double>(
          rows: 1,
          columns: 30,
          elements: HomeFF1BinNetNeuronProperties.layer2Biases
        )
      )
    ),
    Dense(
      units: 1,
      activation: Sigmoid(),
      kernelInitializer: External(
        external: Matrix<Double>(
          rows: 31,
          columns: 1,
          elements: HomeFF1BinNetNeuronProperties.layer3Weights
        )
      ),
      biasInitializer: External(
        external: Matrix<Double>(
          rows: 1,
          columns: 1,
          elements: HomeFF1BinNetNeuronProperties.layer3Biases
        )
      )
    )
  ]
  
  let optimizer: Optimizer? = nil

  let coreFeatureTypes: [FeatureType] = [
    .placeRankMassPercentile,
    .placeRankOutboundTransitionsPercentile,
    .placeRankInboundTransitionsPercentile,
    .weekdayOccurrenceProp,
    .medianDwellTime
  ]
  let dynamicFeatureTypes: [(String, Int)] = []
  let columnMasks: [FeatureVectorMask] = [
    (name: "median_dwell_time", mask: [0])
  ]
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
