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
  let systemInformation: SystemInformation?
  var permissionsState: PermissionsState? {
    return PermissionsState()
  }

  init(id: String = UUID().uuidString, created: Date = now, type: TickType, applicationState: ApplicationState?, batteryState: BatteryState?, wifiRecord: WifiRecord?, activityRecords: [ActivityRecord]?) {
    self.id = id
    self.created = created
    self.type = type
    self.applicationState = applicationState
    self.batteryState = batteryState
    self.wifiRecord = wifiRecord
    self.activityRecords = activityRecords
    self.systemInformation = SystemInformation()
  }
}

extension Tick {

  init?(id: String, created: Date, json: [String: Any]) {
    guard let typeRaw = json["type"] as? String else {
      return nil
    }
    let applicationStateJSON = json["application_state"] as? [String : Any]
    let batteryStateJSON = json["battery_state"] as? [String : Any]
    let wifiRecordJSON = json["wifi_record"] as? [String : Any]
    let activityRecordsJSON = json["activity_records"] as? [[String : Any]]
    self.id = id
    self.created = created
    self.applicationState = ApplicationState(json: applicationStateJSON)
    self.batteryState = BatteryState(json: batteryStateJSON)
    self.wifiRecord = WifiRecord(json: wifiRecordJSON)
    self.activityRecords = activityRecordsJSON.flatMap { $0.flatMap { ActivityRecord(json: $0) }}
    self.systemInformation = SystemInformation()
    switch typeRaw {
    case "silent_push":
      self.type = .silentPush
    case "gps_visit":
      guard let data = json["data"] as? [String : Any],
            let event = GPSVisitEvent(json: data) else {
        return nil
      }
      self.type = .gpsVisit(event: event)
    case "gps_route":
      guard let data = json["data"] as? [String : Any],
            let point = GPSPoint(json: data) else {
        return nil
      }
      self.type = .gpsRoute(point: point)
    case "custom_event":
      guard let data = json["data"] as? [String : Any],
            let name = data["name"] as? String,
            let timestamp = Date.fromJSON(value: data["timestamp"]) else {
        return nil
      }
      self.type = .customEvent(name: name, date: timestamp)
    default:
      return nil
    }
  }
}
