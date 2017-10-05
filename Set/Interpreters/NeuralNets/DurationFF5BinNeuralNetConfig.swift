import Foundation

internal struct DurationFF5BinNeuralNetConfig: NeuralNetConfiguration {
  let layers: [Layer] = [
    Dense(units: 64,
          activation: ReLU(),
          kernelInitializer: External(external: Matrix<Double>(rows: 58,
                                                               columns: 64,
                                                               elements: DurationFF5BinNeuralNetNeuronProperties.layer1Weights)),
          biasInitializer: External(external: Matrix<Double>(rows: 1,
                                                             columns: 64,
                                                             elements: DurationFF5BinNeuralNetNeuronProperties.layer1Biases))),
    Dense(units: 32,
          activation: ReLU(),
          kernelInitializer: External(external: Matrix<Double>(rows: 65,
                                                               columns: 32,
                                                               elements: DurationFF5BinNeuralNetNeuronProperties.layer2Weights)),
          biasInitializer: External(external: Matrix<Double>(rows: 1,
                                                             columns: 32,
                                                             elements: DurationFF5BinNeuralNetNeuronProperties.layer2Biases))),
    Dense(units: 5,
          activation: Softmax(),
          kernelInitializer: External(external: Matrix<Double>(rows: 33,
                                                               columns: 5,
                                                               elements: DurationFF5BinNeuralNetNeuronProperties.layer3Weights)),
          biasInitializer: External(external: Matrix<Double>(rows: 1,
                                                             columns: 5,
                                                             elements: DurationFF5BinNeuralNetNeuronProperties.layer3Biases)))
  ]
  let mask: [[Int]] = [
    [0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 0, 1, 1, 1, 0, 0, 1, 0, 0, 0],
    [0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 1, 1, 0, 1, 1, 1, 1, 1, 1, 0, 0, 1, 1, 1, 0, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1],
    [1, 1, 1, 1, 1],
    [1, 1, 1, 1, 1],
    [1, 1, 1, 1, 1],
    [0, 0, 0, 0, 0],
    [0],
    [0, 0]
  ]
}
