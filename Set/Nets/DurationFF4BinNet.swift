import Foundation
import RxSwift

internal struct DurationFF4BinNet: SetNetConfiguration {
  let name = "duration_ff_4bin"
  let header = ["predicted_duration_start", "predicted_duration_end", "predicted_timestamp_start", "predicted_timestamp_end"]
  let layers = [4, 5]
  let activateFunction = "sigmoid"
  let coreTypes: [FeatureType] = [.currentTime, .transitionStateStart, .transitionStateDuration, .transitionStateKnown, .checkInOccurrences, .checkOutOccurrences]
  let dynamicTypes: [(String, Int)] = []
  let version = 1
  let startingBiases: [[Float]] = []
  let startingWeights: [[Float]] = []

  func getFeatureValues(collection: SetFeatureCollection, output: FeatureVector) -> [Double]? {
    guard
      let max = output.max(),
      let bin = output.index(of: max),
      let transitionStateStart = collection.get(byName: "transition_state_start"),
      let transitionStateDuration = collection.get(byName: "transition_state_duration")
      else { return nil }

    let predictedDurationStart = transitionStateDuration.values[bin]
    let predictedDurationEnd = transitionStateDuration.values[bin + 1]

    return [predictedDurationStart,
            predictedDurationEnd,
            transitionStateStart.values[0] + predictedDurationStart,
            transitionStateStart.values[0] + predictedDurationEnd]
  }
}
