import Foundation
import RxSwift
import UIKit

/// 1-hot encoded UIDeviceBatteryState
internal final class BatteryFeature: FeatureProducer {
  typealias T = UIDeviceBatteryState

  let state: Variable<(UIDeviceBatteryState, Feature)?> = Variable(nil)
  var tickId: String?

  let name = "battery"
  let header = UIDeviceBatteryState.header

  func produce(input: FeatureProducerInput) -> (UIDeviceBatteryState, Feature)? {
    print("battery feature updated")
    let originalStatus = UIDevice.current.isBatteryMonitoringEnabled
    UIDevice.current.isBatteryMonitoringEnabled = true
    let state: UIDeviceBatteryState = UIDevice.current.batteryState
    var vector: [Double] = state.encode()
    vector.append(Double(UIDevice.current.batteryLevel))
    UIDevice.current.isBatteryMonitoringEnabled = originalStatus

    return (
      state,
      toFeature(vector, date: input.date, tickId: input.tickId)
    )
  }

}
