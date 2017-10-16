import UIKit

/// 1-hot encoded UIDeviceBatteryState
internal final class BatteryFeature: FeatureProducer {
  typealias T = BatteryState

  let state: Variable<(BatteryState, Feature)?> = Variable(nil)

  let name = "battery"
  let header = UIDeviceBatteryState.header + ["level"]

  func produce(input: FeatureProducerInput) -> (BatteryState, Feature)? {
    guard let state: BatteryState = input.batteryState else {
      return nil
    }
    // Encode battery state to onehot encoding: [.unknown, .unplugged, .charging, .full]
    var vector: [Double] = state.value.0.encode()
    // Add battery level as 5th vector element
    vector.append(Double(state.value.1))

    return (
      state,
      toFeature(vector, date: input.date)
    )
  }
}
