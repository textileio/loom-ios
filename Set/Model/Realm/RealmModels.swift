import Foundation
import RealmSwift
import Realm

let baseRealmConfig = Realm.Configuration(
  deleteRealmIfMigrationNeeded: true,
  objectTypes: [
    RealmFeature.self,
    RealmFeatureCollection.self,
    RealmInterpreterLog.self,
    RealmLayerData.self,
    RealmEventContextData.self,
    RealmOptimizerData.self,
    RealmActivityRecord.self,
    RealmBounds.self,
    RealmContext.self,
    RealmCondition.self,
    RealmContextHandler.self,
    RealmContextEvent.self,
    SyncAction.self,
    StreamData.self
  ]
)

internal final class RealmFeature: Object {
  @objc dynamic var id: String = ""
  @objc dynamic var name: String = ""
  @objc dynamic var created: Date = now
  @objc dynamic var header: Data = Data()
  @objc dynamic var vector: Data = Data()
  @objc dynamic var version: Int = 1
  @objc dynamic var association: String?

  override static func primaryKey() -> String? {
    return "id"
  }

  override class func shouldIncludeInDefaultSchema() -> Bool {
    return false
  }
}

internal final class RealmFeatureCollection: Object {
  @objc dynamic var id: String = ""
  var features = List<RealmFeature>()
  @objc dynamic var created: Date = now

  override static func primaryKey() -> String? {
    return "id"
  }

  override class func shouldIncludeInDefaultSchema() -> Bool {
    return false
  }
}

internal final class RealmInterpreterLog: Object {
  @objc dynamic var id: String = ""
  @objc dynamic var name: String = ""
  @objc dynamic var created: Date = now
  @objc dynamic var input: RealmFeatureCollection?
  @objc dynamic var validationData: Data?
  @objc dynamic var output: RealmFeature?
  @objc dynamic var validated: Bool = false
  @objc dynamic var correction: RealmFeature?

  override static func primaryKey() -> String? {
    return "id"
  }

  override class func shouldIncludeInDefaultSchema() -> Bool {
    return false
  }
}

internal final class RealmEventContextData: Object {
  static let keyValue = "event_context_data"
  @objc dynamic var key: String = RealmEventContextData.keyValue

  @objc dynamic var contexts: Data?
  @objc dynamic var version: Int = 0

  override static func primaryKey() -> String? {
    return "key"
  }

  override class func shouldIncludeInDefaultSchema() -> Bool {
    return false
  }
}

internal final class RealmLayerData: Object {
  @objc dynamic var id: String = ""
  @objc dynamic var name: String = ""
  @objc dynamic var weights: Data?
  @objc dynamic var order: Int = 0
  @objc dynamic var version: Int = 0

  override static func primaryKey() -> String? {
    return "id"
  }

  override class func shouldIncludeInDefaultSchema() -> Bool {
    return false
  }
}

internal final class RealmOptimizerData: Object {
  @objc dynamic var name: String = ""
  @objc dynamic var iterations: Int = 0
  @objc dynamic var cache: Data = Data()
  @objc dynamic var version: Int = 0

  override static func primaryKey() -> String? {
    return "name"
  }

  override class func shouldIncludeInDefaultSchema() -> Bool {
    return false
  }
}

internal final class RealmActivityRecord: Object {
  @objc dynamic var id: String = ""
  @objc dynamic var stationary = false
  @objc dynamic var walking = false
  @objc dynamic var running = false
  @objc dynamic var automotive = false
  @objc dynamic var cycling = false
  @objc dynamic var unknown = false
  @objc dynamic var timestamp: Date = now
  @objc dynamic var confidence: Int = -1

  override static func primaryKey() -> String? {
    return "id"
  }

  override class func shouldIncludeInDefaultSchema() -> Bool {
    return false
  }
}

internal final class RealmBounds: Object {
  @objc dynamic var id: String = ""
  @objc dynamic var type: String = ""
  @objc dynamic var start: Date?
  @objc dynamic var startWindow: Double = 0
  @objc dynamic var startConfidence: Double = 0
  @objc dynamic var end: Date?
  @objc dynamic var endWindow: Double = 0
  @objc dynamic var endConfidence: Double = 0

  override static func primaryKey() -> String? {
    return "id"
  }

  override class func shouldIncludeInDefaultSchema() -> Bool {
    return false
  }
}

internal final class RealmContext: Object {
  @objc dynamic var id: String = ""
  @objc dynamic var typeA: String = ""
  @objc dynamic var typeB: String = ""
  @objc dynamic var typeC: String = ""
  @objc dynamic var typeD: String = ""
  @objc dynamic var intervalA: Double = 0
  @objc dynamic var locationAX: Double = 0
  @objc dynamic var locationAY: Double = 0
  @objc dynamic var locationBX: Double = 0
  @objc dynamic var locationBY: Double = 0
  var conditions = List<RealmCondition>()

  override static func primaryKey() -> String? {
    return "id"
  }

  override class func shouldIncludeInDefaultSchema() -> Bool {
    return false
  }
}

internal final class RealmCondition: Object {
  @objc dynamic var id: String = ""
  @objc dynamic var type: String = ""
  @objc dynamic var count: Int = 0
  @objc dynamic var interval: Double = 0

  override static func primaryKey() -> String? {
    return "id"
  }

  override class func shouldIncludeInDefaultSchema() -> Bool {
    return false
  }
}

internal final class RealmContextHandler: Object {
  @objc dynamic var id: String = ""
  var context = List<RealmContext>()
  @objc dynamic var delay: Double = 0
  @objc dynamic var type: String = ""
  @objc dynamic var remote: Bool = false
  @objc dynamic var updated: Int = 0
  @objc dynamic var start: Date?
  @objc dynamic var matchCount: Int = 0
  @objc dynamic var notifyStartAfter: Date?

  override static func primaryKey() -> String? {
    return "id"
  }

  override class func shouldIncludeInDefaultSchema() -> Bool {
    return false
  }
}

internal final class RealmContextEvent: Object {
  @objc dynamic var id: String = ""
  @objc dynamic var handlerId: String = ""
  @objc dynamic var type: String = ""
  @objc dynamic var created: Date = Date()
  @objc dynamic var sdkVersion: String = ""
  @objc dynamic var bounds: RealmBounds?
  @objc dynamic var info: Data = Data()

  override static func primaryKey() -> String? {
    return "id"
  }

  override class func shouldIncludeInDefaultSchema() -> Bool {
    return false
  }

  internal func toJSON() -> [String: Any] {
    var json: [String: Any] = [
      "id": id,
      "handler_id": handlerId,
      "type": type,
      "created": created.iso8601,
      "sdk_version": sdkVersion
    ]
    if let start = bounds?.start {
      json["start"] = start.iso8601
      let end = bounds?.end ?? now
      json["duration"] = end.timeIntervalSince(start)
    }
    var infoJSON: [String : [String : Any]] = [:]
    if let persistedInfo = try? JSONSerialization.jsonObject(with: info, options: []),
       let parsedInfo = persistedInfo as? [String : [String : Any]] {
      infoJSON = parsedInfo
    }
    if infoJSON.count > 0 {
      json["info"] = infoJSON
    }
    return json
  }
}
