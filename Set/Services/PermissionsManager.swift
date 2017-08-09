import Foundation
import UIKit
import CoreLocation
import CoreMotion

public class PermissionsManager {

  enum Permission {
    case backgroundRefresh
    case locationAlways
    case locationWhileInUse
    case motionActivity
  }

  private let activityManager = CMMotionActivityManager()
  private let queue = OperationQueue()

  private let locationManager = CLLocationManager()

  public func requestLocationWhileInUse() {
    locationManager.requestWhenInUseAuthorization()
  }

  public func requestLocationAlways() {
    locationManager.requestAlwaysAuthorization()
  }

  public func requestMotionActivityAccess() {
    activityManager.queryActivityStarting(from: Date(), to: Date(), to: queue) { _, _ in }
  }

  var permissions: [Permission] {
    return []
  }

  func check() {

    // Background app refresh (can we process silent push?)

    let status = UIApplication.shared.backgroundRefreshStatus
    switch status {
    case .available:
      print("background refresh available")
    case .denied:
      print("background refresh denied")
    case .restricted:
      print("background refresh restricted")
    }

    // Location

    let enabled = CLLocationManager.locationServicesEnabled()
    if enabled {
      print("location services enabled")
    } else {
      print("location services disabled")
    }

    let sigChangesAvailable = CLLocationManager.significantLocationChangeMonitoringAvailable()
    if sigChangesAvailable {
      print("sig loc change available")
    } else {
      print("sig loc change not available")
    }

    let monitoringAvailable  = CLLocationManager.isMonitoringAvailable(for: CLCircularRegion.self)
    if monitoringAvailable {
      print("region monitoring available")
    } else {
      print("region monitoring unavailable")
    }

    let locationAuthStatus = CLLocationManager.authorizationStatus()
    switch locationAuthStatus {
    case .authorizedAlways:
      print("location authorization - location always")
    case .authorizedWhenInUse:
      print("location authorization - location when in use")
    case .denied:
      print("location authorization - location denied")
    case .restricted:
      print("location authorization - location restricted")
    case .notDetermined:
      print("location authorization - location not detirmined")
    }

    // Motion

    let activityAvailable = CMMotionActivityManager.isActivityAvailable()
    if activityAvailable {
      print("motion activity available")
    } else {
      print("motation activity unavailable")
    }

//    let activityAuthStatus = CMMotionActivityManager.authorizationStatus() // iOS 11 only


    // Doesn't work
    let recordingAuthorized = CMSensorRecorder.isAuthorizedForRecording()
    print("motion recording authorized - \(recordingAuthorized)")


    // No way to get motion authorization status wihout triggering permission prompt

    enum MotionActivityAuthorizationStatus: String {
      case authorized
      case notAuthorized
      case notEntitled
      case notAvailable
      case unknown
    }

    var activityStatus: MotionActivityAuthorizationStatus = .unknown

    let sem = DispatchSemaphore(value: 0)

    activityManager.queryActivityStarting(from: Date(), to: Date(), to: queue) { _, error in
      if let error = error as NSError? {
        if error.code == Int(CMErrorMotionActivityNotAuthorized.rawValue) {
          activityStatus = .notAuthorized
        } else if error.code == Int(CMErrorMotionActivityNotEntitled.rawValue) {
          activityStatus = .notEntitled
        } else if error.code == Int(CMErrorMotionActivityNotAvailable.rawValue) {
          activityStatus = .notAvailable
        } else {
          activityStatus = .unknown
        }
      } else {
        activityStatus = .authorized
      }
      sem.signal()
    }
    sem.wait()

    print("motion activity status - \(activityStatus.rawValue)")

  }

}
