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
    var vector: [Double] = state.encode()
    vector.append(Double(input.batteryLevel))

    return (
      state,
      toFeature(vector, date: input.date)
    )
  }
}
