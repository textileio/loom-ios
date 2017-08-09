import Foundation
import UIKit
import CoreLocation
import CoreMotion

public class PermissionsManager {

  public enum Permission {
    case location(always: Bool)
    case motionActivity
  }

  internal enum Authorization {
    case backgroundRefresh
    case item(permission: Permission)
  }

  internal var authorizations: [Authorization] {
    var items = [Authorization]()
    if permitsBackgroundRefresh() {
      items.append(.backgroundRefresh)
    }
    let always = permitsLocationAlways()
    let whileInUse = permitsLocationWhileInUse()
    if locationSupported() && (always || whileInUse) {
      items.append(.item(permission: .location(always: always)))
    }
    if activityAvailable() && permitsActivity() {
      items.append(.item(permission: .motionActivity))
    }
    return items
  }

  private let activityManager = CMMotionActivityManager()
  private let queue = OperationQueue()

  private let locationManager = CLLocationManager()

  init(desiredPermissions: [Permission]) {

  }

  public func requestLocationWhileInUse() {
    locationManager.requestWhenInUseAuthorization()
  }

  public func requestLocationAlways() {
    locationManager.requestAlwaysAuthorization()
  }

  public func requestMotionActivityAccess() {
    activityManager.queryActivityStarting(from: Date(), to: Date(), to: queue) { _, _ in }
  }

  private func permitsBackgroundRefresh() -> Bool {
    return UIApplication.shared.backgroundRefreshStatus == .available
  }

  private func locationSupported() -> Bool {
    return CLLocationManager.locationServicesEnabled()
      && CLLocationManager.significantLocationChangeMonitoringAvailable()
      && CLLocationManager.isMonitoringAvailable(for: CLCircularRegion.self)
  }

  private func permitsLocationWhileInUse() -> Bool {
    return CLLocationManager.authorizationStatus() == .authorizedWhenInUse
  }

  private func permitsLocationAlways() -> Bool {
    return CLLocationManager.authorizationStatus() == .authorizedAlways
  }

  private func activityAvailable() -> Bool {
    return CMMotionActivityManager.isActivityAvailable()
  }

  private func permitsActivity() -> Bool {
    var permitsActivity = true
    let sem = DispatchSemaphore(value: 0)
    activityManager.queryActivityStarting(from: Date(), to: Date(), to: queue) { _, error in
      if let error = error as NSError? {
        if error.code == Int(CMErrorMotionActivityNotAuthorized.rawValue)
          || error.code == Int(CMErrorMotionActivityNotEntitled.rawValue)
          || error.code == Int(CMErrorMotionActivityNotAvailable.rawValue)
        {
          permitsActivity = false
        }
      }
      sem.signal()
    }
    sem.wait()
    return permitsActivity
  }
}
