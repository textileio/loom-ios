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
  case applicationState
  case batteryState
  case gpsEvent
  case wifiEvent
  case activityRecord
}

internal struct StreamRequest {
  let applicationStates: [ApplicationState]
  let batteryStates: [BatteryState]
  let gpsEvents: [Point]
  let wifiEvents: [WifiVisitsEvent]
  let activityRecords: [ActivityRecord]

  init(applicationStates: [ApplicationState] = [], batteryStates: [BatteryState] = [], gpsEvents: [Point] = [], wifiEvents: [WifiVisitsEvent] = [], activityRecords: [ActivityRecord] = []) {
    self.applicationStates = applicationStates
    self.batteryStates = batteryStates
    self.gpsEvents = gpsEvents
    self.wifiEvents = wifiEvents
    self.activityRecords = activityRecords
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

extension ApplicationState: Streamable {
  var streamType: StreamType { return .applicationState }
  var streamId: String { return id }
  var streamTimestamp: Date { return timestamp }

  var streamData: [String : Any] {
    return [
      "value": value.rawValue
    ]
  }
}

extension BatteryState: Streamable {
  var streamType: StreamType { return .batteryState }
  var streamId: String { return id }
  var streamTimestamp: Date { return timestamp }

  var streamData: [String : Any] {
    return [
      "value1": value.0.rawValue,
      "value2": value.1
    ]
  }
}

extension Point: Streamable {
  var streamType: StreamType { return .gpsEvent }
  var streamId: String { return id }
  var streamTimestamp: Date { return recordTime }

  var streamData: [String : Any] {
    var data: [String : Any] = [
      "location": [location.coordinate.longitude, location.coordinate.latitude],
      "type": type.rawValue,
      "altitude": location.altitude,
      "horizontal_accuracy": location.horizontalAccuracy,
      "vertical_accuracy": location.verticalAccuracy,
      "course": location.course,
      "speed": location.speed,
      "timestamp": location.timestamp.milliseconds
    ]
    if let secondaryTimestamp = secondaryTimestamp {
      data["secondaryTimestamp"] = secondaryTimestamp.milliseconds
    }
    return data
  }
}

extension WifiVisitsEvent: Streamable {
  var streamType: StreamType { return .wifiEvent }
  var streamId: String { return id }
  var streamTimestamp: Date { return action.primaryTimestamp }

  var streamData: [String : Any] {
    var data: [String : Any] = [
      "bssid": bssid,
      "ssid": ssid,
      "event": action.eventType
    ]
    if let secondaryTimestamp = action.secondaryTimestamp {
      data["secondaryTimestamp"] = secondaryTimestamp.milliseconds
    }
    return data
  }
}

extension ActivityRecord: Streamable {
  var streamType: StreamType { return .activityRecord }
  var streamId: String { return id }
  var streamTimestamp: Date { return timestamp }

  var streamData: [String : Any] {
    return [
      "stationary": stationary,
      "walking": walking,
      "running": running,
      "automotive": automotive,
      "cycling": cycling,
      "unknown": unknown,
      "confidence": confidence.rawValue
    ]
  }
}

internal final class StreamPersister {
  private let realm: Realm

  init(realm: Realm) {
    self.realm = realm
  }

  func writer<C>() -> AnyObserver<C> where C: Streamable {
    return AnyObserver<C> { event in
      switch event {
      case .next(let object):
        self.add([object])
      default:
        break
      }
    }
  }

  func writer<C>() -> AnyObserver<Array<C>> where C: Streamable {
    return AnyObserver<Array<C>> { event in
      switch event {
      case .next(let objects):
        self.add(objects)
      default:
        break
      }
    }
  }

  private func add(_ objects: [Streamable]) {
    try! self.realm.write {
      for object in objects {
        let data = StreamData()
        data.id = object.streamId
        data.type = object.streamType.rawValue
        data.timestamp = object.streamTimestamp
        data.data = object.encodeStreamData()
        self.realm.add(data)
      }
    }
  }
}
