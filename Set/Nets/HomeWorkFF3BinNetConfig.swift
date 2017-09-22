import Foundation
import RxSwift

internal struct HomeWorkFF3BinNeuralNetConfig: NeuralNetConfiguration {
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
  let mask: [[Int]] = [
    [1],
    [1],
    [1],
    [1, 1, 1, 1, 1, 1, 1],
    [0, 0, 0, 0, 0, 0, 0, 0],
    [1, 0]
  ]
}
