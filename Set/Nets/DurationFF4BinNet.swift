import Foundation
import RxSwift

internal struct DurationFF4BinNet: SetNetConfiguration {
  let name = "duration_ff_4bin"
  let header = ["predicted_duration_start", "predicted_duration_end", "predicted_timestamp_start", "predicted_timestamp_end"]
  let layers = [4, 5]
  let length = 5
  let activateFunction = "sigmoid"
  let coreTypes: [FeatureType] = [.currentTime, .transitionStateStart, .transitionStateDuration, .transitionStateKnown, .checkInOccurrences, .checkOutOccurrences]
  let dynamicTypes: [(String, Int)] = []
  let version = 1
  let startingBiases: [[Float]] = []
  let startingWeights: [[Float]] = []

  func interpret(collection: SetFeatureCollection, output: FeatureVector) -> (association: String?, values: [Double])? {
    guard
      let max = output.max(),
      let bin = output.index(of: max),
      let transitionStateStart = collection.get(byName: "transition_state_start"),
      let transitionStateDuration = collection.get(byName: "transition_state_duration"),
      let transitionStateStartTimestamp = transitionStateStart.values.first
      else { return nil }

    let predictedDurationStart = transitionStateDuration.values[bin]
    let predictedTimestampStart = transitionStateStartTimestamp + predictedDurationStart
    var predictedDurationEnd: Double
    var predictedTimestampEnd: Double
    if bin == transitionStateDuration.values.count-1 {
      predictedDurationEnd = -1.0 // open ended
      predictedTimestampEnd = -1.0 // open ended
    } else {
      predictedDurationEnd = transitionStateDuration.values[bin + 1]
      predictedTimestampEnd = transitionStateStartTimestamp + predictedDurationEnd
    }

    return (transitionStateStart.association, [predictedDurationStart, predictedDurationEnd, predictedTimestampStart, predictedTimestampEnd])
  }

  func correct(value: Double, logs: [SetNetLog]) -> [SetNetLog] {
    var corrected: [SetNetLog] = []

    for log in logs {
      guard
        let output = log.output,
        let max = output.vector.max(),
        let selectedBin = output.vector.index(of: max),
        let transitionStateStart = log.input.get(byName: "transition_state_start"),
        let transitionStateDuration = log.input.get(byName: "transition_state_duration"),
        let transitionStateStartTimestamp = transitionStateStart.values.first
        else {
        corrected.append(log)
        continue
      }

      var correctBin = 0
      for (bin, val) in transitionStateDuration.values.enumerated() {
        if value > val {
          correctBin = bin
        }
      }

      guard selectedBin != correctBin else {
        corrected.append(log)
        continue
      }

      let predictedDurationStart = transitionStateDuration.values[correctBin]
      let predictedTimestampStart = transitionStateStartTimestamp + predictedDurationStart
      var predictedDurationEnd: Double
      var predictedTimestampEnd: Double
      if correctBin == transitionStateDuration.values.count-1 {
        predictedDurationEnd = -1.0 // open ended
        predictedTimestampEnd = -1.0 // open ended
      } else {
        predictedDurationEnd = transitionStateDuration.values[correctBin + 1]
        predictedTimestampEnd = transitionStateStartTimestamp + predictedDurationEnd
      }

      let values = [predictedDurationStart, predictedDurationEnd, predictedTimestampStart, predictedTimestampEnd]
      let vector = OneHotEncoder.encode(labels: [correctBin], count: header.count).map { Float($0) }

      corrected.append(log.add(correction: SetFeature(name: output.name,
                                                      created: output.created,
                                                      header: output.header,
                                                      values: values,
                                                      vector: vector,
                                                      version: 1,
                                                      association: output.association)))
      print(vector)
    }

    return corrected
  }

}
