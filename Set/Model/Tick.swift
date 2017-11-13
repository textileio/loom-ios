import Foundation

internal enum TickType {
  case silentPush
  case gpsVisit(event: GPSVisitEvent)
  case gpsRoute(point: GPSPoint)
  case customEvent(name: String, date: Date)
}

internal struct Tick {
  let id: String
  let created: Date
  let type: TickType
  let applicationState: ApplicationState?
  let batteryState: BatteryState?
  let activityRecords: [ActivityRecord]?
  let wifiRecord: WifiRecord?

  init(id: String = UUID().uuidString, created: Date = now, type: TickType, applicationState: ApplicationState?, batteryState: BatteryState?, wifiRecord: WifiRecord?, activityRecords: [ActivityRecord]?) {
    self.id = id
    self.created = created
    self.type = type
    self.applicationState = applicationState
    self.batteryState = batteryState
    self.wifiRecord = wifiRecord
    self.activityRecords = activityRecords
  }
}
