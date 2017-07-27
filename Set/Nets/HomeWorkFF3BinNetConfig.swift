import Foundation
import RxSwift

internal final class HomeWorkFF3BinNetConfig: SetNetConfiguration {
  let name = "home_work_ff_3bin"
  let header = ["predicted_homish"]

  let layers: [Layer] = [
    Dense(units: 124,
          activation: Tanh(),
          kernelInitializer: External(external: Matrix<Double>(rows: 11,
                                                               columns: 124,
                                                               elements: HomeWorkFF3BinNetNeuronProperties.layer1Weights)),
          biasInitializer: External(external: Matrix<Double>(rows: 1,
                                                             columns: 124,
                                                             elements: HomeWorkFF3BinNetNeuronProperties.layer1Biases))),
    Dense(units: 64,
          activation: ReLU(),
          kernelInitializer: External(external: Matrix<Double>(rows: 125,
                                                               columns: 64,
                                                               elements: HomeWorkFF3BinNetNeuronProperties.layer2Weights)),
          biasInitializer: External(external: Matrix<Double>(rows: 1,
                                                             columns: 64,
                                                             elements: HomeWorkFF3BinNetNeuronProperties.layer2Biases))),
    Dense(units: 2,
          activation: Sigmoid(),
          kernelInitializer: External(external: Matrix<Double>(rows: 65,
                                                               columns: 2,
                                                               elements: HomeWorkFF3BinNetNeuronProperties.layer3Weights)),
          biasInitializer: External(external: Matrix<Double>(rows: 1,
                                                             columns: 2,
                                                             elements: HomeWorkFF3BinNetNeuronProperties.layer3Biases)))
  ]

  let optimizer: Optimizer? = nil

  let coreFeatureTypes: [FeatureType] = [
    .placeRankMassPercentile,
    .placeRankOutboundTransitionsPercentile,
    .placeRankInboundTransitionsPercentile,
    .weekdayOccurrenceProp,
    .daytimeOccurrenceProp,
    .medianDwellTime
  ]
  let dynamicFeatureTypes: [(String, Int)] = []
  let columnMasks: [FeatureVectorMask] = [
    (name: "daytime_proportion", mask: [0, 0, 0, 0, 0, 0, 0, 0]),
    (name: "median_dwell_time", mask: [0, 0])
  ]
  let outputVectorSize = 2

  let version = 6
  let capabilities: [SetNetCapability] = [.log]

  func interpret(collection: SetFeatureCollection, output: FeatureVector) -> (association: String?, values: [Double])? {
    guard
      let placeRankMassPercentile = collection.get(byName: "place_rank_mass_percentile"),
      let placeId = placeRankMassPercentile.association
      else { return nil }
    
    let homeBin: Double = output[0] < 0.50 ? 0: 1
    let workBin: Double = output[1] < 0.50 ? 0: 1
    
    return (placeId, [homeBin, workBin])
  }
}
