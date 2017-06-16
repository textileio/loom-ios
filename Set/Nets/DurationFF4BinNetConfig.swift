import Foundation
import RxSwift

internal struct DurationFF4BinNetConfig: SetNetConfiguration {
  let name = "duration_ff_4bin"
  let header = ["predicted_duration_start", "predicted_duration_end", "predicted_timestamp_start", "predicted_timestamp_end"]
  let layers = [4, 5]
  let length = 5
  let activateFunction = "sigmoid"
  let learningRate: Float = 0.01
  let coreFeatureTypes: [FeatureType] = [.currentTime, .transitionStateStart, .transitionStateDuration, .transitionStateKnown, .checkInOccurrences, .checkOutOccurrences]
  let dynamicFeatureTypes: [(String, Int)] = []
  let columnMasks: [SetVectorMask] = [
    (name: "current_time", mask: [0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 1, 1, 1, 0, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 0, 0, 0, 0, 0]),
    (name: "transition_state_start", mask: [0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 1, 1, 1, 0, 1, 1, 1, 1, 0, 1, 0, 1, 1, 1, 0, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1]),
    (name: "transition_state_known", mask: [0])
  ]
  let version = 3
  let startingBiases: [[Float]] = []
  let startingWeights: [[Float]] = []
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
      let vector = OneHotEncoder.encode(labels: [correctBin], count: length).map { Float($0) }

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
