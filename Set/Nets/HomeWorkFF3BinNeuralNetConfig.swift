import Foundation
import RxSwift

internal struct HomeWorkFF2BinNeuralNetConfig: NeuralNetConfiguration {
  let layers: [Layer] = [
    Dense(units: 32,
          activation: Tanh(),
          kernelInitializer: External(external: Matrix<Double>(rows: 19,
                                                               columns: 32,
                                                               elements: HomeWorkFF3BinNeuralNetNeuronProperties.layer1Weights)),
          biasInitializer: External(external: Matrix<Double>(rows: 1,
                                                             columns: 32,
                                                             elements: HomeWorkFF3BinNeuralNetNeuronProperties.layer1Biases))),
    Dense(units: 18,
          activation: ReLU(),
          kernelInitializer: External(external: Matrix<Double>(rows: 33,
                                                               columns: 18,
                                                               elements: HomeWorkFF3BinNeuralNetNeuronProperties.layer2Weights)),
          biasInitializer: External(external: Matrix<Double>(rows: 1,
                                                             columns: 18,
                                                             elements: HomeWorkFF3BinNeuralNetNeuronProperties.layer2Biases))),
    Dense(units: 2,
          activation: Sigmoid(),
          kernelInitializer: External(external: Matrix<Double>(rows: 19,
                                                               columns: 2,
                                                               elements: HomeWorkFF3BinNeuralNetNeuronProperties.layer3Weights)),
          biasInitializer: External(external: Matrix<Double>(rows: 1,
                                                             columns: 2,
                                                             elements: HomeWorkFF3BinNeuralNetNeuronProperties.layer3Biases)))
  ]
  let mask: [[Int]] = [
    [1],
    [1],
    [1],
    [1, 1, 1, 1, 1, 1, 1],
    [1, 1, 1, 1, 1, 1, 1, 1],
    [0, 0]
  ]
}
