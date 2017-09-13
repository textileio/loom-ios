import Foundation
import UIKit

extension UIApplicationState: CustomStringConvertible, EncodableEnum {
  public var description: String {
    switch self {
    case .active:
      return "active"
    case .inactive:
      return "inactive"
    case .background:
      return "background"
    }
  }
  static var header: [String] {
    return [
      UIApplicationState.active.description,
      UIApplicationState.inactive.description,
      UIApplicationState.background.description
    ]
  }
  var value: Int { return self.rawValue }
}
