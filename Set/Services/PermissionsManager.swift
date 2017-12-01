import Foundation
import CoreLocation
import CoreMotion

internal final class PermissionsManager {

  private let activityManager = CMMotionActivityManager()
  private let queue = OperationQueue()

  private let locationManager = CLLocationManager()

  private let motionActivityKey = "SetSDK.motionActivityEnabled"

  internal var motionActivityEnabled: Bool {
    return UserDefaults.standard.bool(forKey: motionActivityKey)
  }

  internal func requestLocationWhileInUse() {
    locationManager.requestWhenInUseAuthorization()
  }

  internal func requestLocationAlways() {
    locationManager.requestAlwaysAuthorization()
  }

  internal func requestMotionActivityAccess() {
    activityManager.queryActivityStarting(from: now, to: now, to: queue) { _, _ in }
    enableMotionActivity()
  }

  internal func enableMotionActivity() {
    UserDefaults.standard.set(true, forKey: motionActivityKey)
    UserDefaults.standard.synchronize()
  }

  internal func disableMotionActivity() {
    UserDefaults.standard.set(false, forKey: motionActivityKey)
    UserDefaults.standard.synchronize()
  }

  internal init() {}
}
