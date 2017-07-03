import Foundation
import RxSwift

internal final class WorkFF1BinNetConfig: SetNetConfiguration {
  let name = "work_ff_1bin"
  let header = ["predicted_work"]

  let layers: [Layer] = [
    Dense(units: 32,
          activation: ReLU(),
          kernelInitializer: External(external: Matrix<Double>(rows: 4,
                                                               columns: 32,
                                                               elements: WorkFF1BinNetNeuronProperties.layer1Weights)),
          biasInitializer: External(external: Matrix<Double>(rows: 1,
                                                             columns: 32,
                                                             elements: WorkFF1BinNetNeuronProperties.layer1Biases))),
    Dense(units: 8,
          activation: ReLU(),
          kernelInitializer: External(external: Matrix<Double>(rows: 33,
                                                               columns: 8,
                                                               elements: WorkFF1BinNetNeuronProperties.layer2Weights)),
          biasInitializer: External(external: Matrix<Double>(rows: 1,
                                                             columns: 8,
                                                             elements: WorkFF1BinNetNeuronProperties.layer2Biases))),
    Dense(units: 1,
          activation: Sigmoid(),
          kernelInitializer: External(external: Matrix<Double>(rows: 9,
                                                               columns: 1,
                                                               elements: WorkFF1BinNetNeuronProperties.layer3Weights)),
          biasInitializer: External(external: Matrix<Double>(rows: 1,
                                                             columns: 1,
                                                             elements: WorkFF1BinNetNeuronProperties.layer3Biases)))
  ]
  let optimizer: Optimizer? = nil

  let coreFeatureTypes: [FeatureType] = [.placeRankMassPercentile, .placeRankOutboundTransitionsPercentile, .placeRankInboundTransitionsPercentile, .weekdayOccurrenceProp, .medianDwellTime, .nineToFiveProportion, .elevenToThreeProportion]
  let dynamicFeatureTypes: [(String, Int)] = []
  let columnMasks: [FeatureVectorMask] = [
    (name: "place_rank_mass_percentile", mask: [1]),
    (name: "place_rank_outbound_transitions_percentile", mask: [0]),
    (name: "place_rank_inbound_transitions_percentile", mask: [0]),
    (name: "weekday_occurrence_proportion", mask: [0, 1, 1, 0, 0, 0, 1]),
    (name: "median_dwell_time", mask: [0]),
    (name: "nine_to_five_proportion", mask: [0]),
    (name: "eleven_to_three_proportion", mask: [0])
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

    return (placeId, [bin < 0.99 ? 0: 1])
  }
}
