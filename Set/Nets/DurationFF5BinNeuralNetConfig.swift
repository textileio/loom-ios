import Foundation

internal struct DurationFF5BinNeuralNetConfig: NeuralNetConfiguration {
  let layers: [Layer] = [
    Dense(units: 64,
          activation: ReLU(),
          kernelInitializer: External(external: Matrix<Double>(rows: 58,
                                                               columns: 64,
                                                               elements: DurationFF5BinNetNeuronProperties.layer1Weights)),
          biasInitializer: External(external: Matrix<Double>(rows: 1,
                                                             columns: 64,
                                                             elements: DurationFF5BinNetNeuronProperties.layer1Biases))),
    Dense(units: 32,
          activation: ReLU(),
          kernelInitializer: External(external: Matrix<Double>(rows: 65,
                                                               columns: 32,
                                                               elements: DurationFF5BinNetNeuronProperties.layer2Weights)),
          biasInitializer: External(external: Matrix<Double>(rows: 1,
                                                             columns: 32,
                                                             elements: DurationFF5BinNetNeuronProperties.layer2Biases))),
    Dense(units: 5,
          activation: Softmax(),
          kernelInitializer: External(external: Matrix<Double>(rows: 33,
                                                               columns: 5,
                                                               elements: DurationFF5BinNetNeuronProperties.layer3Weights)),
          biasInitializer: External(external: Matrix<Double>(rows: 1,
                                                             columns: 5,
                                                             elements: DurationFF5BinNetNeuronProperties.layer3Biases)))
  ]
  let optimizer: Optimizer? = RMSProp(loss: CategoricalCrossentropy())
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

//  func validate(logs: [InterpreterLog], value: Double, date: Date, association: String?) -> [InterpreterLog] {
//    guard let association = association else { return [] }
//    var validated: [InterpreterLog] = []
//
//    // Validate each log with the observed duration value
//    for log in logs {
//      guard
//        let output = log.output,
//        let max = output.vector.max(),
//        let selectedBin = output.vector.index(of: max),
//        let transitionStateStart = log.input.get(byName: FeatureType.dwellStart.rawValue),
//        let transitionStateDuration = log.input.get(byName: FeatureType.dwellDuration.rawValue),
//        let transitionStateStartTimestamp = transitionStateStart.values.first
//        else {
//        continue
//      }
//
//      // Ignore logs that don't match the current association
//      guard
//        transitionStateStart.association == association,
//        transitionStateDuration.association == association
//        else {
//        continue
//      }
//
//      // Determine the correct bin index from the observed duration value
//      let correctBin = getBinIndex(fromBins: transitionStateDuration.values, forValue: value)
//
//      // If the log output is correct, mark it as validated
//      guard selectedBin != correctBin else {
//        validated.append(log.validate())
//        continue
//      }
//
//      // If the log output is not correct, re-interpret the output with the correct bin index
//      let values = getValues(duration: transitionStateDuration, timestamp: transitionStateStartTimestamp, bin: correctBin)
//
//      // Create the correct output vector
//      let vector = OneHotEncoder.encode(labels: [correctBin], count: outputVectorSize).map { Double($0) }
//
//      // Mark the log as validated and add the correction
//      validated.append(log.validate(correction: Feature(name: output.name,
//                                                        created: date,
//                                                        header: output.header,
//                                                        values: values,
//                                                        vector: vector,
//                                                        version: 1,
//                                                        association: output.association)))
//    }
//
//    return validated
//  }

}
