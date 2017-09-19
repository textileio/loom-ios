import Foundation
import RxSwift

internal final class DurationFF5BinNetConfig: NeuralNetConfiguration {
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

  // Gets the index of the bin that the given value falls into
  func getBinIndex(fromBins bins: [Double], forValue value: Double) -> Int {
    var index = 0
    for (i, val) in bins.enumerated() where value > val {
      index = i
    }
    return index
  }

  // Turns a prediction's hot bin into a meaningful duration and time span.
//  private func getValues(duration: Feature, timestamp: Double, bin: Int) -> [Double] {
//    let predictedDurationStart = duration.values[bin]
//    let predictedTimestampStart = timestamp + predictedDurationStart
//    var predictedDurationEnd: Double
//    var predictedTimestampEnd: Double
//    if bin == duration.values.count - 1 {
//      predictedDurationEnd = -1.0 // open ended
//      predictedTimestampEnd = -1.0 // open ended
//    } else {
//      predictedDurationEnd = duration.values[bin + 1]
//      predictedTimestampEnd = timestamp + predictedDurationEnd
//    }
//    return [predictedDurationStart, predictedDurationEnd, predictedTimestampStart, predictedTimestampEnd]
//  }

  // MARK: InterpreterConfiguration

  let name = "duration_ff_5bin"
  let header = ["predicted_duration_start", "predicted_duration_end", "predicted_timestamp_start", "predicted_timestamp_end"]
  let version = 7
//  let coreFeatureTypes: [FeatureType] = [
//    .currentTime,
//    .dwellStart,
//    .dwellDuration,
//    .checkInOccurrences,
//    .checkOutOccurrences,
//    .batteryState,
//    .nineToFiveProportion,
//    .medianDwellTime
//  ]
  let dynamicFeatureTypes: [(String, Int)] = []
//  let columnMasks: [FeatureVectorMask] = [
//    (type: .currentTime, mask: [0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 0, 1, 1, 1, 0, 0, 1, 0, 0, 0]),
//    (type: .dwellStart, mask: [0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 1, 1, 0, 1, 1, 1, 1, 1, 1, 0, 0, 1, 1, 1, 0, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1]),
//    (type: .batteryState, mask: [0, 0, 0, 0, 0]),
//    (type: .nineToFiveProportion, mask: [0]),
//    (type: .medianDwellTime, mask: [0, 0])
//  ]
  let outputVectorSize = 5
  let capabilities: [InterpreterCapability] = [.update, .log]

  func interpret(collection: FeatureCollection, output: [Double]) -> (association: String?, values: [Double])? {
    guard
      let max = output.max(),
      let bin = output.index(of: max)//,
//      let dwellStart = collection.get(byName: FeatureType.dwellStart.rawValue),
//      let dwellDuration = collection.get(byName: FeatureType.dwellDuration.rawValue),
//      let dwellStartTimestamp = dwellStart.values.first
      else { return nil }

    // Get the duration and time span represented by the output's hot bin
//    let values = getValues(duration: dwellDuration, timestamp: dwellStartTimestamp, bin: bin)

//    return (dwellStart.association, values)
    return nil
  }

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
