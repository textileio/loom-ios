import Foundation

internal struct StreamData: Codable, Equatable {
  let id: String
  let type: String
  let timestamp: Date
  let sdkVersion: String
  let data: Data

  init(id: String, type: String, timestamp: Date = now, sdkVersion: String, data: Data = Data()) {
    self.id = id
    self.type = type
    self.timestamp = timestamp
    self.sdkVersion = sdkVersion
    self.data = data
  }

  func toJSON() -> [String: Any] {
    var json: [String: Any] = [
      "id": id,
      "type": type,
      "timestamp": timestamp.milliseconds,
      "timestamp_iso": timestamp.iso8601Local,
      "sdk_version": sdkVersion
    ]
    if let parsedData = try? JSONSerialization.jsonObject(with: data, options: []),
       let dataJSON = parsedData as? [String : Any] {
      json["data"] = dataJSON
    }
    return json
  }

  static func ==(lhs: StreamData, rhs: StreamData) -> Bool {
    return lhs.id == rhs.id
      && lhs.type == rhs.type
      && lhs.timestamp == rhs.timestamp
      && lhs.sdkVersion == rhs.sdkVersion
      && lhs.data == rhs.data
  }
}

internal enum StreamType: String {
  case tick
}

internal struct StreamRequest {
  let ticks: [Tick]

  init(ticks: [Tick] = []) {
    self.ticks = ticks
  }
}

internal protocol Streamable {
  var streamType: StreamType { get }
  var streamId: String { get }
  var streamTimestamp: Date { get }
  var streamData: [String : Any] { get }
}

extension Streamable {

  func encodeStreamData() -> Data {
    let encoded = try? JSONSerialization.data(withJSONObject: streamData, options: [])
    return encoded ?? Data()
  }
}

extension Tick: Streamable {
  var streamType: StreamType { return .tick }
  var streamId: String { return id }
  var streamTimestamp: Date { return created }

  var streamData: [String : Any] {
    var data: [String : Any] = [:]
    if let applicationState = applicationState {
      data["application_state"] = [
        "value": applicationState.value.rawValue,
        "timestamp": applicationState.timestamp.iso8601Local
      ]
    }
    if let batteryState = batteryState {
      data["battery_state"] = [
        "value1": batteryState.value.0.rawValue,
        "value2": batteryState.value.1,
        "timestamp": batteryState.timestamp.iso8601Local
      ]
    }
    if let activityRecords = activityRecords {
      var records: [[String : Any]] = []
      for record in activityRecords {
        records.append(["timestamp": record.timestamp.iso8601Local,
                        "confidence": record.confidence.rawValue,
                        "value": record.compact()])
      }
      data["activity_records"] = records
    }
    if let wifiRecord = wifiRecord {
      data["wifi_record"] = [
        "timestamp": wifiRecord.timestamp.iso8601Local,
        "bssid": wifiRecord.bssid,
        "ssid": wifiRecord.ssid
      ]
    }

    if let systemInformation = systemInformation {
      let osInformation = [
        "name": systemInformation.osInformation.name as Any,
        "release": systemInformation.osInformation.release as Any,
        "revision": systemInformation.osInformation.revision as Any,
        "type": systemInformation.osInformation.type as Any,
        "version": systemInformation.osInformation.version
      ]
      data["system_information"] = [
        "hostname": systemInformation.hostname as Any,
        "model": systemInformation.model as Any,
        "manufacturer": systemInformation.manufacturer as Any,
        "version": systemInformation.version,
        "os_information": osInformation
      ]
    }

    if let permissionsState = permissionsState {
      data["permissions_state"] = [
        "timestamp": permissionsState.timestamp.iso8601Local,
        "motion_permissions": permissionsState.motionPermissions,
        "location_services_enabled": permissionsState.locationServicesEnabled,
        "location_permissions": permissionsState.locationPermissions.rawValue
      ]
    }

    switch type {
    case .silentPush:
      data["type"] = "silent_push"
    case .gpsVisit(let event):
      data["type"] = "gps_visit"
      var action: [String: Any] = [
        "type": event.action.eventType,
        "primary_timestamp": event.action.primaryTimestamp.iso8601Local
      ]
      if let secondaryTimestamp = event.action.secondaryTimestamp {
        action["secondary_timestamp"] = secondaryTimestamp.iso8601Local
      }
      data["data"] = [
        "action": action,
        "coordinate": [event.coordinate.longitude,
                       event.coordinate.latitude],
        "horizontal_accuracy": event.horizontalAccuracy
      ]
    case .gpsRoute(let point):
      data["type"] = "gps_route"
      var location: [String : Any] = [
        "timestamp": point.location.timestamp.iso8601Local,
        "coordinate": [point.location.coordinate.longitude,
                       point.location.coordinate.latitude],
        "altitude": point.location.altitude,
        "speed": point.location.speed,
        "course": point.location.course,
        "horizontal_accuracy": point.location.horizontalAccuracy,
        "vertical_accuracy": point.location.verticalAccuracy
      ]
      if let floor = point.floor {
        location["floor"] = floor
      }
      data["data"] = [
        "timestamp": point.timestamp.iso8601Local,
        "location": location
      ]
    case .customEvent(let name, let date):
      data["type"] = "custom_event"
      data["data"] = [
        "name": name,
        "timestamp": date.iso8601Local
      ]
    }

    return data
  }
}

internal final class StreamPersister {
  let queue: PersistentQueue<StreamData>

  init(queue: PersistentQueue<StreamData>) {
    self.queue = queue
  }

  func write<C>(_ streamable: C) where C: Streamable {
    let streamData = StreamData(
      id: streamable.streamId,
      type: streamable.streamType.rawValue,
      timestamp: streamable.streamTimestamp,
      sdkVersion: SetSDK.instance.version,
      data: streamable.encodeStreamData()
    )
    queue.enqueue(item: streamData)
  }
}
