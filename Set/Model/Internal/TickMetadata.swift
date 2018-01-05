import CoreMotion
import CoreLocation

internal struct TickMetadata {

  internal struct PermissionsInformation {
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
      let release: String = Sysctl.osRelease
      let revision: Int32 = Sysctl.osRev
      let type: String = Sysctl.osType
      let version: String = Sysctl.osVersion
    }
    let hostname: String = Sysctl.hostName
    let machine: String = Sysctl.machine
    let model: String = Sysctl.model
    let osInformation: OperatingSystemInformation = OperatingSystemInformation()
    let version: String = Sysctl.version
    let activeCPUs: Int32 = Sysctl.activeCPUs
  }

  var permissions: PermissionsInformation {
    return PermissionsInformation()
  }
  let systemInformation: SystemInformation = SystemInformation()
  let timestamp: Date

  init(timestamp: Date = now) {
    self.timestamp = timestamp
  }
}
