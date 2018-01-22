import Foundation
import CoreLocation
import CoreMotion

public final class PermissionsHelper {

  private static let locationManager = CLLocationManager()

  public static func requestLocationWhileInUse() {
    PermissionsHelper.locationManager.requestWhenInUseAuthorization()
  }

  public static func requestLocationAlways() {
    PermissionsHelper.locationManager.requestAlwaysAuthorization()
  }

  public static func requestMotionActivityAccess() {
    CMMotionActivityManager.requestPermission()
  }
}

public extension CMMotionActivityManager {

  private static let motionActivityPermissionKey = "SetSDK.motionActivityEnabled"

  static var permissionGranted: Bool {
    if #available(iOS 11.0, *) {
      let status: CMAuthorizationStatus = CMMotionActivityManager.authorizationStatus()
      switch status {
      case .authorized:
        return true
      default:
        return false
      }
    } else {
      return UserDefaults.standard.bool(forKey: CMMotionActivityManager.motionActivityPermissionKey)
    }
  }

  static func requestPermission() {
    let activityManager = CMMotionActivityManager()
    let queue = OperationQueue()
    activityManager.queryActivityStarting(from: now, to: now, to: queue) { _, _ in }
    enableMotionActivity()
  }

  static func enableMotionActivity() {
    UserDefaults.standard.set(true, forKey: CMMotionActivityManager.motionActivityPermissionKey)
    UserDefaults.standard.synchronize()
  }
}
