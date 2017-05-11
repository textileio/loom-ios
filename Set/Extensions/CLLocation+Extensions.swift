import Foundation
import CoreLocation

extension CLLocation {

  var milliseconds: TimeInterval {
    return self.timestamp.timeIntervalSince1970 * 1000
  }
  
}
