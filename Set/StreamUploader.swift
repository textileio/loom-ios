import Foundation
import RealmSwift

internal final class StreamData: Object {
  @objc dynamic var _id: String = UUID().uuidString
  @objc dynamic var id: String = ""
  @objc dynamic var type: String = ""
  @objc dynamic var timestamp: Date = now
  @objc dynamic var data: String = ""

  override static func primaryKey() -> String? {
    return "_id"
  }

  override class func shouldIncludeInDefaultSchema() -> Bool {
    return false
  }

  func toJSON() -> [String: Any] {
    return [
      "id": id,
      "type": type,
      "timestamp": timestamp.milliseconds,
      "data": data
    ]
  }
}

internal enum StreamType: String {
  case gpsEvent
  case wifiEvent
  case activityRecord
  case applicationState
  case batteryState
}

internal protocol Streamable {
  var streamType: StreamType { get }
  var streamId: String { get }
  var streamTimestamp: Date { get }
  var streamData: [String : Any] { get }
}

extension Streamable {

  func encodeStreamData() -> String? {
    guard let data = try? JSONSerialization.data(withJSONObject: streamData, options: []) else {
      return nil
    }
    return String(data: data, encoding: .utf8)
  }
}

extension Point: Streamable {
  var streamType: StreamType { return .gpsEvent }
  var streamAssociation: String { return id }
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
    if let timestamp2 = secondaryTimestamp {
      data["timestamp2"] = timestamp2.milliseconds
    }
    return data
  }
}

internal final class StreamUploader {

  private let realm: Realm
  private let maxBatchSize = 100

  init(realm: Realm) {
    self.realm = realm
  }

  func writer<C>() -> AnyObserver<C> where C: Streamable {
    return AnyObserver<C> { event in
      switch event {
      case .next(let object):
        try! self.realm.write {
          let data = StreamData()
          data.id = object.streamId
          data.type = object.streamType.rawValue
          data.timestamp = object.streamTimestamp
          if let encoded = object.encodeStreamData() {
            data.data = encoded
          }
          self.realm.add(data)
        }
      default:
        break
      }
    }
  }
}
