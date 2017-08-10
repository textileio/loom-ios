public extension SetSDK {
  public static func requestLocationWhileInUse() {
    SetSDK.instance.permissionsManager.requestLocationWhileInUse()
  }

  public static func requestLocationAlways() {
    SetSDK.instance.permissionsManager.requestLocationAlways()
  }

  public static func requestMotionActivityAccess() {
    SetSDK.instance.permissionsManager.requestMotionActivityAccess()
  }

  public static func enableMotionActivity() {
    SetSDK.instance.permissionsManager.enableMotionActivity()
  }
}
