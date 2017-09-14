import Foundation
import RxSwift
import UIKit

/// 1-hot encoded UIDeviceBatteryState
internal class BatteryFeature: FeatureProducer {
  typealias E = UIDeviceBatteryState

  let state: Variable<UIDeviceBatteryState?> = Variable(nil)
  let output: Variable<Feature?> = Variable(nil)

  var name = "battery"
  var header = UIDeviceBatteryState.header

  func produce(atDate date: Date = now) -> (UIDeviceBatteryState, Feature)? {
    let originalStatus = UIDevice.current.isBatteryMonitoringEnabled
    UIDevice.current.isBatteryMonitoringEnabled = true
    let state: UIDeviceBatteryState = UIDevice.current.batteryState
    var vector: [Double] = state.encode()
    vector.append(Double(UIDevice.current.batteryLevel))
    UIDevice.current.isBatteryMonitoringEnabled = originalStatus

    return (
      state,
      Feature(name: name, created: now, header: header, vector: vector, version: version)
    )
  }

}
