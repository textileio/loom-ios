public extension SetSDK {
  public static func requestLocationWhileInUse() {
    SetSDK.instance.internalConfiguration.permissionsManager.requestLocationWhileInUse()
  }

  public static func requestLocationAlways() {
    SetSDK.instance.internalConfiguration.permissionsManager.requestLocationAlways()
  }

  public static func requestMotionActivityAccess() {
    SetSDK.instance.internalConfiguration.permissionsManager.requestMotionActivityAccess()
  }

  public static func enableMotionActivity() {
    SetSDK.instance.internalConfiguration.permissionsManager.enableMotionActivity()
  }
}
