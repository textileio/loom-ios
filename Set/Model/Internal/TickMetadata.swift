import CoreMotion
import CoreLocation
import AVFoundation

internal struct PermissionsState {
  var motionPermissions: Bool {
    return CMMotionActivityManager.permissionGranted
  }
  var locationServicesEnabled: Bool {
    return CLLocationManager.locationServicesEnabled()
  }
  var locationPermissions: CLAuthorizationStatus {
    return CLLocationManager.authorizationStatus()
  }
}

internal struct SystemInformation {
  internal struct OperatingSystemInformation {
    let name: String? = "iOS"
    let release: String? = Sysctl.osRelease
    let revision: Int32? = Sysctl.osRev
    let type: String? = Sysctl.osType
    let version: String = Sysctl.osVersion
  }
  let hostname: String? = Sysctl.hostName
  let model: String? = Sysctl.model
  let manufacturer: String? = "Apple"
  let version: String = Sysctl.version
  let osInformation: OperatingSystemInformation = OperatingSystemInformation()
}
