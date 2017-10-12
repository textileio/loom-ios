import Foundation
import UIKit

/// 1-hot encoded UIDeviceBatteryState
internal final class BatteryFeature: FeatureProducer {
  typealias T = UIDeviceBatteryState

  let state: Variable<(UIDeviceBatteryState, Feature)?> = Variable(nil)

  let name = "battery"
  let header = UIDeviceBatteryState.header + ["level"]

  func produce(input: FeatureProducerInput) -> (UIDeviceBatteryState, Feature)? {
    let state: UIDeviceBatteryState = input.batteryState
    // Encode battery state to onehot encoding: [.unknown, .unplugged, .charging, .full]
    var vector: [Double] = state.encode()
    // Add battery level as 5th vector element
    vector.append(Double(input.batteryLevel))

    return (
      state,
      toFeature(vector, date: input.date)
    )
  }
}
