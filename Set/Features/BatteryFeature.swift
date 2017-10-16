import Foundation
import UIKit

/// 1-hot encoded UIDeviceBatteryState
internal final class BatteryFeature: FeatureProducer {
  typealias T = (UIDeviceBatteryState, Float)

  let state: Variable<((UIDeviceBatteryState, Float), Feature)?> = Variable(nil)

  let name = "battery"
  let header = UIDeviceBatteryState.header + ["level"]

  func produce(input: FeatureProducerInput) -> ((UIDeviceBatteryState, Float), Feature)? {
    guard let state: (UIDeviceBatteryState, Float) = input.batteryState?.value else {
      return nil
    }
    // Encode battery state to onehot encoding: [.unknown, .unplugged, .charging, .full]
    var vector: [Double] = state.0.encode()
    // Add battery level as 5th vector element
    vector.append(Double(state.1))

    return (
      state,
      toFeature(vector, date: input.date)
    )
  }
}
