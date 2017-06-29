import Foundation
import RxSwift

internal final class DurationFF5BinNetConfig: SetNetConfiguration {
  let name = "duration_ff_5bin"
  let header = ["predicted_duration_start", "predicted_duration_end", "predicted_timestamp_start", "predicted_timestamp_end"]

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

  let coreFeatureTypes: [FeatureType] = [.currentTime, .transitionStateStart, .transitionStateDuration, .transitionStateKnown, .checkInOccurrences, .checkOutOccurrences]
  let dynamicFeatureTypes: [(String, Int)] = []
  let columnMasks: [FeatureVectorMask] = [
    (name: "current_time", mask: [0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 0, 1, 1, 1, 0, 0, 1, 0, 0, 0]),
    (name: "transition_state_start", mask: [0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 1, 1, 0, 1, 1, 1, 1, 1, 1, 0, 0, 1, 1, 1, 0, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1]),
    (name: "transition_state_known", mask: [0])
  ]
  let outputVectorSize = 5

  let version = 4
  let capabilities: [SetNetCapability] = [.learn, .log]

  func interpret(collection: SetFeatureCollection, output: FeatureVector) -> (association: String?, values: [Double])? {
    guard
      let max = output.max(),
      let bin = output.index(of: max),
      let transitionStateStart = collection.get(byName: "transition_state_start"),
      let transitionStateDuration = collection.get(byName: "transition_state_duration"),
      let transitionStateStartTimestamp = transitionStateStart.values.first
      else { return nil }

    let values = getValues(duration: transitionStateDuration, timestamp: transitionStateStartTimestamp, bin: bin)

    return (transitionStateStart.association, values)
  }

  func validate(logs: [SetNetLog], value: Double, date: Date, association: String?) -> [SetNetLog] {
    guard let association = association else { return [] }
    var validated: [SetNetLog] = []

    for log in logs {
      guard
        let output = log.output,
        let max = output.vector.max(),
        let selectedBin = output.vector.index(of: max),
        let transitionStateStart = log.input.get(byName: "transition_state_start"),
        let transitionStateDuration = log.input.get(byName: "transition_state_duration"),
        let transitionStateStartTimestamp = transitionStateStart.values.first
        else {
        continue
      }

      guard
        transitionStateStart.association == association,
        transitionStateDuration.association == association
        else {
        continue
      }

      var correctBin = 0
      for (bin, val) in transitionStateDuration.values.enumerated() where value > val {
        correctBin = bin
      }

      guard selectedBin != correctBin else {
        validated.append(log.validate())
        continue
      }

      let values = getValues(duration: transitionStateDuration, timestamp: transitionStateStartTimestamp, bin: correctBin)
      let vector = OneHotEncoder.encode(labels: [correctBin], count: outputVectorSize).map { Double($0) }

      validated.append(log.validate(correction: SetFeature(name: output.name,
                                                           created: date,
                                                           header: output.header,
                                                           values: values,
                                                           vector: vector,
                                                           version: 1,
                                                           association: output.association)))
    }

    return validated
  }

  private func getValues(duration: SetFeature, timestamp: Double, bin: Int) -> [Double] {
    let predictedDurationStart = duration.values[bin]
    let predictedTimestampStart = timestamp + predictedDurationStart
    var predictedDurationEnd: Double
    var predictedTimestampEnd: Double
    if bin == duration.values.count-1 {
      predictedDurationEnd = -1.0 // open ended
      predictedTimestampEnd = -1.0 // open ended
    } else {
      predictedDurationEnd = duration.values[bin + 1]
      predictedTimestampEnd = timestamp + predictedDurationEnd
    }
    return [predictedDurationStart, predictedDurationEnd, predictedTimestampStart, predictedTimestampEnd]
  }

}
