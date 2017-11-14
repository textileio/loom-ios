import Foundation

internal protocol TickGenerator {
  init(instance: SetSDK)
  var isSyncable: Bool { get }
  func generate(type: TickType, completion: @escaping (Tick) -> Void)
}

internal final class ProductionTickGenerator: TickGenerator {
  let instance: SetSDK
  let isSyncable: Bool = true

  init(instance: SetSDK = SetSDK.instance) {
    self.instance = instance
  }

  func generate(type: TickType, completion: @escaping (Tick) -> Void) {
    instance.applicationStateProvider.getLatest { applicationState in
      self.instance.batteryStateProvider.getLatest { batteryState in
        self.instance.wifiRecordsProvider.getLatest { wifiRecord in
          self.instance.activityRecordsProvider.getLatest { activityRecords in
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
}
