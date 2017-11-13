import Foundation
import RealmSwift

internal final class StreamData: Object {
  @objc dynamic var _id: String = UUID().uuidString
  @objc dynamic var id: String = ""
  @objc dynamic var type: String = ""
  @objc dynamic var timestamp: Date = now
  @objc dynamic var data: Data = Data()

  override static func primaryKey() -> String? {
    return "_id"
  }

  override class func shouldIncludeInDefaultSchema() -> Bool {
    return false
  }

  func toJSON() -> [String: Any] {
    var json: [String: Any] = [
      "id": id,
      "type": type,
      "timestamp": timestamp.milliseconds
    ]
    if let parsedData = try? JSONSerialization.jsonObject(with: data, options: []),
       let dataJSON = parsedData as? [String : Any] {
      json["data"] = dataJSON
    }
    return json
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
      data["applicationState"] = [
        "value": applicationState.value.rawValue,
        "timestamp": applicationState.timestamp.milliseconds
      ]
    }
    if let batteryState = batteryState {
      data["batteryState"] = [
        "value1": batteryState.value.0.rawValue,
        "value2": batteryState.value.1,
        "timestamp": batteryState.timestamp.milliseconds
      ]
    }
    if let activityRecords = activityRecords {
      var records: [[String : Any]] = []
      for record in activityRecords {
        records.append(["timestamp": record.timestamp.milliseconds,
                        "stationary": record.stationary,
                        "walking": record.walking,
                        "running": record.running,
                        "automotive": record.automotive,
                        "cycling": record.cycling,
                        "unknown": record.unknown,
                        "confidence": record.confidence.rawValue])
      }
      data["activityRecords"] = records
    }
    if let wifiRecord = wifiRecord {
      data["wifiRecord"] = [
        "recordDate": wifiRecord.recordDate.milliseconds,
        "bssid": wifiRecord.bssid,
        "ssid": wifiRecord.ssid
      ]
    }

    switch type {
    case .silentPush:
      data["type"] = "silentPush"
    case .gpsVisit(let event):
      data["type"] = "gpsVisit"
      var action: [String: Any] = [
        "type": event.action.eventType,
        "primaryTimestamp": event.action.primaryTimestamp.milliseconds,
      ]
      if let secondaryTimestamp = event.action.secondaryTimestamp {
        action["secondaryTimestamp"] = secondaryTimestamp.milliseconds
      }
      data["data"] = [
        "event": [
          "action": action
        ],
        "coordinate": event.coordinate,
        "horizontalAccuracy": event.horizontalAccuracy
      ]
    case .gpsRoute(let point):
      data["type"] = "gpsRoute"
      var location: [String : Any] = [
        "timestamp": point.location.timestamp.milliseconds,
        "coordinate": [point.location.coordinate.longitude,
                       point.location.coordinate.latitude],
        "altitude": point.location.altitude,
        "speed": point.location.speed,
        "course": point.location.course,
        "horizontalAccuracy": point.location.horizontalAccuracy,
        "verticalAccuracy": point.location.verticalAccuracy
      ]
      if let floor = point.location.floor?.level {
        location["floor"] = floor
      }
      data["data"] = [
        "recordTime": point.recordTime.milliseconds,
        "location": location
      ]
    case .customEvent(let name, let date):
      data["type"] = "customEvent"
      data["data"] = [
        "name": name,
        "date": date.milliseconds
      ]
    }

    return data
  }
}

internal final class StreamPersister {
  let realm: Realm
  let persistant: Bool

  init(realm: Realm, persistant: Bool) {
    self.realm = realm
    self.persistant = persistant
  }

  func write<C>(_ streamable: C) where C: Streamable {
    try! realm.write {
      let data = StreamData()
      data.id = streamable.streamId
      data.type = streamable.streamType.rawValue
      data.timestamp = streamable.streamTimestamp
      data.data = streamable.encodeStreamData()
      realm.add(data)
    }
  }
}
