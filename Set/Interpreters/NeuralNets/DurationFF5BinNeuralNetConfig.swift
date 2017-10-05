import Foundation

internal struct DurationFF5BinNeuralNetConfig: NeuralNetConfiguration {
  let layers: [Layer] = [
    Dense(units: 64,
          activation: ReLU(),
          kernelInitializer: External(external:
            Matrix<Double>(DurationFF5BinNeuralNetNeuronProperties.layer1Weights,
                           rows: 58, columns: 64)),
          biasInitializer: External(external:
            Matrix<Double>(DurationFF5BinNeuralNetNeuronProperties.layer1Biases,
                           rows: 1, columns: 64))),
    Dense(units: 32,
          activation: ReLU(),
          kernelInitializer: External(external:
            Matrix<Double>(DurationFF5BinNeuralNetNeuronProperties.layer2Weights,
                           rows: 65, columns: 32)),
          biasInitializer: External(external:
            Matrix<Double>(DurationFF5BinNeuralNetNeuronProperties.layer2Biases,
                           rows: 1, columns: 32))),
    Dense(units: 5,
          activation: Softmax(),
          kernelInitializer: External(external:
            Matrix<Double>(DurationFF5BinNeuralNetNeuronProperties.layer3Weights,
                           rows: 33, columns: 5)),
          biasInitializer: External(external:
            Matrix<Double>(DurationFF5BinNeuralNetNeuronProperties.layer3Biases,
                           rows: 1, columns: 5)))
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
