import Foundation
import RxSwift

internal final class HomeWorkFF3BinNetConfig: NeuralNetConfiguration {
  let layers: [Layer] = [
    Dense(units: 32,
          activation: Tanh(),
          kernelInitializer: External(external: Matrix<Double>(rows: 12,
                                                               columns: 32,
                                                               elements: HomeWorkFF3BinNetNeuronProperties.layer1Weights)),
          biasInitializer: External(external: Matrix<Double>(rows: 1,
                                                             columns: 32,
                                                             elements: HomeWorkFF3BinNetNeuronProperties.layer1Biases))),
    Dense(units: 18,
          activation: ReLU(),
          kernelInitializer: External(external: Matrix<Double>(rows: 33,
                                                               columns: 18,
                                                               elements: HomeWorkFF3BinNetNeuronProperties.layer2Weights)),
          biasInitializer: External(external: Matrix<Double>(rows: 1,
                                                             columns: 18,
                                                             elements: HomeWorkFF3BinNetNeuronProperties.layer2Biases))),
    Dense(units: 2,
          activation: Sigmoid(),
          kernelInitializer: External(external: Matrix<Double>(rows: 19,
                                                               columns: 2,
                                                               elements: HomeWorkFF3BinNetNeuronProperties.layer3Weights)),
          biasInitializer: External(external: Matrix<Double>(rows: 1,
                                                             columns: 2,
                                                             elements: HomeWorkFF3BinNetNeuronProperties.layer3Biases)))
  ]
  let optimizer: Optimizer? = nil

  // MARK: InterpreterConfiguration

  let name = "home_work_ff_3bin"
  let header = ["predicted_homish"]
  let version = 6
//  let coreFeatureTypes: [FeatureType] = [
//    .rankTotalDurationPercentile,
//    .placeRankOutboundTransitionsPercentile,
//    .placeRankInboundTransitionsPercentile,
//    .weekdayOccurrenceProp,
//    .daytimeOccurrenceProp,
//    .medianDwellTime
//  ]
  let dynamicFeatureTypes: [(String, Int)] = []
//  let columnMasks: [FeatureVectorMask] = [
//    (type: .daytimeOccurrenceProp, mask: [0, 0, 0, 0, 0, 0, 0, 0]),
//    (type: .medianDwellTime, mask: [1, 0])
//  ]
  let outputVectorSize = 2
  let capabilities: [InterpreterCapability] = [.log]

  func interpret(collection: FeatureCollection, output: [Double]) -> (association: String?, values: [Double])? {
//    guard
//      let rankTotalDurationPercentile = collection.get(byName: FeatureType.rankTotalDurationPercentile.rawValue),
//      let placeId = rankTotalDurationPercentile.association
//      else { return nil }
//    let homeBin: Double = output[0] < 0.50 ? 0: 1
//    let workBin: Double = output[1] < 0.50 ? 0: 1
//    return (placeId, [homeBin, workBin])
    return nil
  }

}
