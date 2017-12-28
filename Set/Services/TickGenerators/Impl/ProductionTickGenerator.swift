internal final class ProductionTickGenerator: TickGenerator {
  let instance: SetSDK
  let isSyncable: Bool = true

  private let applicationStateProvider = ApplicationStateProvider()
  private let batteryStateProvider = BatteryStateProvider()
  private let wifiRecordsProvider = WifiRecordsProvider()
  private let activityRecordsProvider = ActivityRecordsProvider()

  init(instance: SetSDK = SetSDK.instance) {
    self.instance = instance
  }

  func generate(type: TickType, completion: @escaping (Tick?) -> Void) {
    applicationStateProvider.getLatest { applicationState in
      self.batteryStateProvider.getLatest { batteryState in
        self.wifiRecordsProvider.getLatest { wifiRecord in
          self.getActivityRecords { activityRecords in
            completion(Tick(type: type,
                            applicationState: applicationState,
                            batteryState: batteryState,
                            wifiRecord: wifiRecord,
                            activityRecords: activityRecords))
          }
        }
      }
    }
  }

  func getActivityRecords(completion: @escaping ([ActivityRecord]?) -> Void) {
    guard instance.internalConfiguration.permissionsManager.motionActivityEnabled else {
      completion(nil)
      return
    }
    activityRecordsProvider.getLatest { activityRecords in
      completion(activityRecords)
    }
  }
}
