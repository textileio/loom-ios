import Foundation
import RxSwift

internal struct DurationFF4BinNet: SetNetConfiguration {
  let name = "duration_ff_4bin"
  let header = ["predicted_duration_start", "predicted_duration_end", "predicted_timestamp_start", "predicted_timestamp_end"]
  let coreTypes =  FeatureTypes.all

  func getFeatureValues(net: SetNet) -> [Double]? {
    guard
      let input = net.latestInput.value,
      let output = net.latestOutput.last
      else { return nil }

    guard
      let max = output.max(),
      let bin = output.index(of: max),
      let transitionStateStart = input.get(byName: "transition_state_start"),
      let transitionStateDuration = input.get(byName: "transition_state_duration")
      else { return nil }

    let predictedDurationStart = transitionStateDuration.values[bin]
    let predictedDurationEnd = transitionStateDuration.values[bin + 1]

    return [predictedDurationStart,
            predictedDurationEnd,
            transitionStateStart.values[0] + predictedDurationStart,
            transitionStateStart.values[0] + predictedDurationEnd]
  }
}
