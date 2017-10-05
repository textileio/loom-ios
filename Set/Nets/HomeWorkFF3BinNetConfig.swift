import Foundation

internal final class HomeWorkFF3BinNetConfig: NeuralNetConfiguration {
  let layers: [Layer] = [
    Dense(units: 32,
          activation: Tanh(),
          kernelInitializer: External(external:
            Matrix<Double>(HomeWorkFF3BinNetNeuronProperties.layer1Weights,
                           rows: 19, columns: 32)),
          biasInitializer: External(external:
            Matrix<Double>(HomeWorkFF3BinNetNeuronProperties.layer1Biases,
                           rows: 1, columns: 32))),
    Dense(units: 18,
          activation: ReLU(),
          kernelInitializer: External(external:
            Matrix<Double>(HomeWorkFF3BinNetNeuronProperties.layer2Weights,
                           rows: 33, columns: 18)),
          biasInitializer: External(external:
            Matrix<Double>(HomeWorkFF3BinNetNeuronProperties.layer2Biases,
                           rows: 1, columns: 18))),
    Dense(units: 2,
          activation: Sigmoid(),
          kernelInitializer: External(external:
            Matrix<Double>(HomeWorkFF3BinNetNeuronProperties.layer3Weights,
                           rows: 19, columns: 2)),
          biasInitializer: External(external:
            Matrix<Double>(HomeWorkFF3BinNetNeuronProperties.layer3Biases,
                           rows: 1, columns: 2)))
  ]
  let optimizer: Optimizer? = nil

  // MARK: InterpreterConfiguration

  let name = "home_work_ff_3bin"
  let header = ["predicted_homish"]
  let version = 7
  let coreFeatureTypes: [FeatureType] = [
    .rankTotalDurationPercentile,
    .placeRankOutboundTransitionsPercentile,
    .placeRankInboundTransitionsPercentile,
    .weekdayOccurrenceProp,
    .daytimeOccurrenceProp,
    .medianDwellTime
  ]
  let dynamicFeatureTypes: [(String, Int)] = []
  let columnMasks: [FeatureVectorMask] = [
    (type: .medianDwellTime, mask: [0, 0])
  ]
  let outputVectorSize = 2
  let capabilities: [InterpreterCapability] = [.log]

  func interpret(collection: FeatureCollection, output: FeatureVector) -> (association: String?, values: [Double])? {
    guard
      let rankTotalDurationPercentile = collection.get(byName: FeatureType.rankTotalDurationPercentile.rawValue),
      let placeId = rankTotalDurationPercentile.association
      else { return nil }
    let homeBin: Double = output[0] < 0.95 ? 0: 1
    let workBin: Double = output[1] < 0.95 ? 0: 1
    return (placeId, [homeBin, workBin])
  }

}
