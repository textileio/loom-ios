import Foundation
import UIKit

extension UIDeviceBatteryState: CustomStringConvertible, EncodableEnum {
  public var description: String {
    switch self {
    case .unknown:
      return "unknown"
    case .unplugged:
      return "unplugged"
    case .charging:
      return "charging"
    case .full:
      return "full"
    }
  }
  static var header: [String] {
    return [
      UIDeviceBatteryState.unknown.description,
      UIDeviceBatteryState.unplugged.description,
      UIDeviceBatteryState.charging.description,
      UIDeviceBatteryState.full.description,
      "level"
    ]
  }
  var value: Int { return self.rawValue }
}
