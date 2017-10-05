import Foundation

internal struct HomeWorkFF2BinNeuralNetConfig: NeuralNetConfiguration {
  let layers: [Layer] = [
    Dense(units: 32,
          activation: Tanh(),
          kernelInitializer: External(external:
            Matrix<Double>(HomeWorkFF3BinNeuralNetNeuronProperties.layer1Weights,
                           rows: 19, columns: 32)),
          biasInitializer: External(external:
            Matrix<Double>(HomeWorkFF3BinNeuralNetNeuronProperties.layer1Biases,
                           rows: 1, columns: 32))),
    Dense(units: 18,
          activation: ReLU(),
          kernelInitializer: External(external:
            Matrix<Double>(HomeWorkFF3BinNeuralNetNeuronProperties.layer2Weights,
                           rows: 33, columns: 18)),
          biasInitializer: External(external:
            Matrix<Double>(HomeWorkFF3BinNeuralNetNeuronProperties.layer2Biases,
                           rows: 1, columns: 18))),
    Dense(units: 2,
          activation: Sigmoid(),
          kernelInitializer: External(external:
            Matrix<Double>(HomeWorkFF3BinNeuralNetNeuronProperties.layer3Weights,
                           rows: 19, columns: 2)),
          biasInitializer: External(external:
            Matrix<Double>(HomeWorkFF3BinNeuralNetNeuronProperties.layer3Biases,
                           rows: 1, columns: 2)))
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
