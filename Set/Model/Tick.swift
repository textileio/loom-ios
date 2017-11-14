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

extension Tick {

  init?(id: String, created: Date, json: [String: Any]) {
    guard let typeRaw = json["type"] as? String,
          let applicationStateJSON = json["applicationState"] as? [String : Any],
          let batteryStateJSON = json["batteryState"] as? [String : Any],
          let wifiRecordJSON = json["wifiRecord"] as? [String : Any],
          let activityRecordsJSON = json["activityRecords"] as? [[String : Any]] else {
      return nil
    }
    self.id = id
    self.created = created
    self.applicationState = ApplicationState(json: applicationStateJSON)
    self.batteryState = BatteryState(json: batteryStateJSON)
    self.wifiRecord = WifiRecord(json: wifiRecordJSON)
    self.activityRecords = activityRecordsJSON.flatMap { ActivityRecord(json: $0) }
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
            let timestamp = (data["timestamp"] as? Int).flatMap({
              Date(millisecondsSince1970: $0)
            }) else {
        return nil
      }
      self.type = .customEvent(name: name, date: timestamp)
    default:
      return nil
    }
  }
}
