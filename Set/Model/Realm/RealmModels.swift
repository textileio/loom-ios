import Foundation
import RealmSwift
import Realm

let baseRealmConfig = Realm.Configuration(
  deleteRealmIfMigrationNeeded: true,
  objectTypes: [
    Token.self,
    RealmUserInfo.self,
    RealmWifiRecord.self,
    RealmWifiLocation.self,
    RealmWifiTripSummary.self,
    RealmWifiDwellSummary.self,
    RealmWifiState.self,
    RealmWifiVisitsEvent.self,
    RealmPoint.self,
    RealmLabel.self,
    RealmPlace.self,
    RealmBin.self,
    RealmHistogram.self,
    RealmTransition.self,
    RealmFeature.self,
    RealmFeatureCollection.self,
    RealmInterpreterLog.self,
    RealmLayerData.self,
    RealmEventContextData.self,
    RealmOptimizerData.self,
    RealmGPSTripSummary.self,
    RealmGPSDwellSummary.self,
    RealmActivityRecord.self,
    RealmState.self,
    RealmBounds.self,
    RealmContextState.self,
    RealmPlaceContextState.self,
    RealmTripContextState.self,
    RealmContextStateCollection.self,
    RealmContext.self,
    RealmCondition.self,
    RealmContextHandler.self,
    RealmContextEvent.self,
    SyncAction.self
  ]
)

internal final class Token: Object {
  dynamic var accessToken: String = ""
  dynamic var accessTokenExpiration: Date = now
  dynamic var refreshToken: String = ""
  dynamic var refreshTokenExpiration: Date = now
  dynamic var subjectId: String = ""
  dynamic var scope: String = TokenScope.none.rawValue
  
  override static func primaryKey() -> String? {
    return "scope"
  }

  override class func shouldIncludeInDefaultSchema() -> Bool {
    return false
  }

  func isValidForSubjectId(_ subjectId: String) -> Bool {
    return subjectId == self.subjectId && accessTokenExpiration.compare(now) == .orderedDescending
  }
}

internal enum TokenScope: String {
  case none
  case client
  case user
}

internal final class TokenData {
  
  static private(set) var instance: TokenData!
  
  private var clientToken: Token?
  private var userToken: Token?
  
  private let realm: Realm
  
  static func initialize(realm: Realm) {
    instance = TokenData(realm: realm)
  }
  
  func tokenForScope(_ tokenScope: TokenScope) -> Token? {
    return realm.object(ofType: Token.self, forPrimaryKey: tokenScope.rawValue)
  }
  
  func set(token: Token, forScope scope: TokenScope) {
    guard scope != .none else { return }
    token.scope = scope.rawValue
    try! realm.write {
      realm.add(token, update: true)
    }
  }
  
  func clearTokenForScope(_ scope: TokenScope) {
    if let token = tokenForScope(scope) {
      try! realm.write {
        realm.delete(token)
      }
    }
  }
  
  func clearAllTokens() {
    clearTokenForScope(.client)
    clearTokenForScope(.user)
  }
  
  private init(realm: Realm) {
    self.realm = realm
  }
}

internal final class RealmUserInfo: Object {
  static let keyValue = "user_info"
  dynamic var key: String = RealmUserInfo.keyValue

  dynamic var deviceToken: String?
  dynamic var lastSeen: Date?
  dynamic var motionActivityEnabled = false

  override static func primaryKey() -> String? {
    return "key"
  }

  override class func shouldIncludeInDefaultSchema() -> Bool {
    return false
  }
}

internal final class RealmWifiLocation: Object {
  dynamic var locationId: String = ""
  dynamic var id: String = ""
  dynamic var bssid: String = ""
  dynamic var ssid: String = ""
  dynamic var clusterId: String?
  dynamic var recordDate: Date = now

  override static func primaryKey() -> String? {
    return "locationId"
  }

  override class func shouldIncludeInDefaultSchema() -> Bool {
    return false
  }
}

internal final class RealmWifiVisitsEvent: Object {
  dynamic var id: String = UUID().uuidString
  dynamic var bssid: String = ""
  dynamic var ssid: String = ""
  dynamic var event: String = ""
  dynamic var timestamp: Date = now
  dynamic var secondaryTimestamp: Date?
  dynamic var synced: Bool = false

  func toJSON() -> [String: Any] {
    var properties: [String : Any] = [
      "id": id,
      "bssid": bssid,
      "ssid": ssid,
      "event": event,
      "timestamp": timestamp.milliseconds
    ]
    if let secondaryTimestamp = secondaryTimestamp {
      properties["secondaryTimestamp"] = secondaryTimestamp.milliseconds
    }
    return properties
  }

  override static func primaryKey() -> String? {
    return "id"
  }

  override class func shouldIncludeInDefaultSchema() -> Bool {
    return false
  }
}

internal final class RealmWifiRecord: Object {
  dynamic var key: String = ""
  dynamic var id: String = ""
  dynamic var bssid: String = ""
  dynamic var ssid: String = ""
  dynamic var recordDate: Date = now

  override static func primaryKey() -> String? {
    return "key"
  }

  override class func shouldIncludeInDefaultSchema() -> Bool {
    return false
  }
}

internal final class RealmPoint: Object {
  dynamic var id: String = ""
  dynamic var recordTime: Date = now
  dynamic var type: String = ""
  dynamic var longitude: Double = 0
  dynamic var latitude: Double = 0
  dynamic var altitude: Double = 0
  dynamic var horizontalAccuracy: Double = 0
  dynamic var verticalAccuracy: Double = 0
  dynamic var course: Double = 0
  dynamic var speed: Double = 0
  dynamic var timestamp: Date = now
  dynamic var timestamp2: Date?
  dynamic var onRoute: Bool = false
  dynamic var inSummary: Bool = false
  dynamic var synced: Bool = false

  override static func primaryKey() -> String? {
    return "id"
  }

  override class func shouldIncludeInDefaultSchema() -> Bool {
    return false
  }

  func toJSON() -> [String: Any] {
    var properties: [String : Any] = [
      "id": id,
      "recordTime": recordTime.milliseconds,
      "type": type,
      "altitude": altitude,
      "horizontal_accuracy": horizontalAccuracy,
      "vertical_accuracy": verticalAccuracy,
      "course": course,
      "speed": speed,
      "timestamp": timestamp.milliseconds
    ]
    if let timestamp2 = timestamp2 {
      properties["timestamp2"] = timestamp2.milliseconds
    }
    return [
      "geometry": [
        "coordinates": [longitude, latitude],
        "type": "Point"
      ],
      "properties": properties,
      "type": "Feature"
    ]
  }
}

internal final class RealmPlace: Object {
  dynamic var id: String = ""
  dynamic var count: Int = 1
  dynamic var mass: Double = 0.0
  dynamic var medianX: Double = 0.0
  dynamic var medianY: Double = 0.0
  dynamic var rawMedianX: Double = 0.0
  dynamic var rawMedianY: Double = 0.0
  dynamic var neighborId: String = ""
  dynamic var distToNeighbor: Double = 0.0
  dynamic var createdAt = now
  dynamic var lastUpdate = now
  dynamic var predictedParent: String?
  dynamic var varianceX: Double = 0.0
  dynamic var varianceY: Double = 0.0
  dynamic var latestPointCovariance: Double = 0.0
  dynamic var label: String?

  override static func primaryKey() -> String? {
    return "id"
  }

  override class func shouldIncludeInDefaultSchema() -> Bool {
    return false
  }
}

internal final class RealmLabel: Object {
  dynamic var id: String = ""
  dynamic var text: String = ""
  dynamic var association: String = ""
  dynamic var updated: Date = now
  dynamic var created: Date = now

  override static func primaryKey() -> String? {
    return "id"
  }

  override class func shouldIncludeInDefaultSchema() -> Bool {
    return false
  }
}

internal final class RealmBin: Object {
  dynamic var id: String = ""
  dynamic var center: Double = 0.0
  dynamic var count: Int = 1
  dynamic var bucketId: String = ""
  dynamic var parentId: String = ""

  override static func primaryKey() -> String? {
    return "id"
  }

  override class func shouldIncludeInDefaultSchema() -> Bool {
    return false
  }
}

internal final class RealmHistogram: Object {
  dynamic var id: String = ""
  dynamic var association: String?
  dynamic var kmax: Int = 48
  dynamic var domainMin: Double = Double.greatestFiniteMagnitude
  dynamic var domainMax: Double = Double.leastNormalMagnitude
  dynamic var isWeighted: Bool = false
  dynamic var isGrowable: Bool = true
  dynamic var type: Int = 0
  dynamic var timeZone: String = "GMT"

  override static func primaryKey() -> String? {
    return "id"
  }

  override class func shouldIncludeInDefaultSchema() -> Bool {
    return false
  }
}

internal final class RealmTransition: Object {
  dynamic var id: String = ""
  dynamic var leftId: String = ""
  dynamic var rightId: String = ""
  dynamic var count: Int = 1
  dynamic var between: Double = 0.0
  dynamic var lastObserved: Date = now
  dynamic var parentId: String = ""

  override static func primaryKey() -> String? {
    return "id"
  }

  override class func shouldIncludeInDefaultSchema() -> Bool {
    return false
  }
}

internal final class RealmFeature: Object {
  dynamic var id: String = ""
  dynamic var name: String = ""
  dynamic var created: Date = now
  dynamic var header: Data = Data()
  dynamic var vector: Data = Data()
  dynamic var version: Int = 1
  dynamic var association: String?

  override static func primaryKey() -> String? {
    return "id"
  }

  override class func shouldIncludeInDefaultSchema() -> Bool {
    return false
  }
}

internal final class RealmFeatureCollection: Object {
  dynamic var id: String = ""
  var features = List<RealmFeature>()
  dynamic var created: Date = now

  override static func primaryKey() -> String? {
    return "id"
  }

  override class func shouldIncludeInDefaultSchema() -> Bool {
    return false
  }
}

internal final class RealmInterpreterLog: Object {
  dynamic var id: String = ""
  dynamic var name: String = ""
  dynamic var created: Date = now
  dynamic var input: RealmFeatureCollection?
  dynamic var validationData: Data?
  dynamic var output: RealmFeature?
  dynamic var validated: Bool = false
  dynamic var correction: RealmFeature?

  override static func primaryKey() -> String? {
    return "id"
  }

  override class func shouldIncludeInDefaultSchema() -> Bool {
    return false
  }
}

internal final class RealmEventContextData: Object {
  dynamic var id: String = ""
  dynamic var name: String = ""
  dynamic var contexts: Data?
  dynamic var version: Int = 0

  override static func primaryKey() -> String? {
    return "id"
  }

  override class func shouldIncludeInDefaultSchema() -> Bool {
    return false
  }
}

internal final class RealmLayerData: Object {
  dynamic var id: String = ""
  dynamic var name: String = ""
  dynamic var weights: Data?
  dynamic var order: Int = 0
  dynamic var version: Int = 0

  override static func primaryKey() -> String? {
    return "id"
  }

  override class func shouldIncludeInDefaultSchema() -> Bool {
    return false
  }
}

internal final class RealmOptimizerData: Object {
  dynamic var name: String = ""
  dynamic var iterations: Int = 0
  dynamic var cache: Data = Data()
  dynamic var version: Int = 0

  override static func primaryKey() -> String? {
    return "name"
  }

  override class func shouldIncludeInDefaultSchema() -> Bool {
    return false
  }
}

internal final class RealmGPSTripSummary: Object {
  static let keyValue = "trip_summary"
  dynamic var key: String = RealmGPSTripSummary.keyValue
  dynamic var previousDwell: RealmGPSDwellSummary?
  dynamic var beginTimestamp: Date = now
  dynamic var beginPlace: RealmPlace?
  dynamic var endTimestamp: Date = now
  dynamic var endPlace: RealmPlace?
  dynamic var distance: Double = 0
  dynamic var primaryMode: Int = -1

  override static func primaryKey() -> String? {
    return "key"
  }

  override class func shouldIncludeInDefaultSchema() -> Bool {
    return false
  }
}

internal final class RealmGPSDwellSummary: Object {
  static let keyValue = "dwell_summary"
  dynamic var key: String = RealmGPSDwellSummary.keyValue
  dynamic var beginTimestamp: Date = now
  dynamic var place: RealmPlace?
  dynamic var endTimestamp: Date = now

  override static func primaryKey() -> String? {
    return "key"
  }

  override class func shouldIncludeInDefaultSchema() -> Bool {
    return false
  }
}

internal final class RealmActivityRecord: Object {
  dynamic var id: String = ""
  dynamic var stationary = false
  dynamic var walking = false
  dynamic var running = false
  dynamic var automotive = false
  dynamic var cycling = false
  dynamic var unknown = false
  dynamic var timestamp: Date = now
  dynamic var confidence: Int = -1
  dynamic var onRoute: Bool = false
  dynamic var synced: Bool = false

  override static func primaryKey() -> String? {
    return "id"
  }

  override class func shouldIncludeInDefaultSchema() -> Bool {
    return false
  }

  func toJSON() -> [String: Any] {
    return [
      "id": id,
      "stationary": stationary,
      "walking": walking,
      "running": running,
      "automotive": automotive,
      "cycling": cycling,
      "unknown": unknown,
      "timestamp": timestamp.milliseconds,
      "confidence": confidence
    ]
  }
}

internal final class RealmState: Object {
  static let keyValue = "location_state"
  dynamic var key: String = RealmState.keyValue
  dynamic var type: String = ""
  dynamic var begin: Date?
  dynamic var cluster: RealmPlace?
  dynamic var tripSummary: RealmGPSTripSummary?
  dynamic var dwellSummary: RealmGPSDwellSummary?

  override static func primaryKey() -> String? {
    return "key"
  }

  override class func shouldIncludeInDefaultSchema() -> Bool {
    return false
  }
}

internal final class RealmWifiTripSummary: Object {
  static let keyValue = "wifi_trip_summary"
  dynamic var key: String = RealmWifiTripSummary.keyValue
  dynamic var previousDwell: RealmWifiDwellSummary?
  dynamic var beginTimestamp: Date = now
  dynamic var beginLocation: RealmWifiLocation?
  dynamic var endTimestamp: Date = now
  dynamic var endLocation: RealmWifiLocation?

  override static func primaryKey() -> String? {
    return "key"
  }

  override class func shouldIncludeInDefaultSchema() -> Bool {
    return false
  }
}

internal final class RealmWifiDwellSummary: Object {
  static let keyValue = "wifi_dwell_summary"
  dynamic var key: String = RealmWifiDwellSummary.keyValue
  dynamic var beginTimestamp: Date = now
  dynamic var location: RealmWifiLocation?
  dynamic var endTimestamp: Date = now

  override static func primaryKey() -> String? {
    return "key"
  }

  override class func shouldIncludeInDefaultSchema() -> Bool {
    return false
  }
}

internal final class RealmWifiState: Object {
  static let keyValue = "wifi_location_state"
  dynamic var key: String = RealmWifiState.keyValue
  dynamic var type: String = ""
  dynamic var begin: Date?
  dynamic var location: RealmWifiLocation?
  dynamic var tripSummary: RealmWifiTripSummary?
  dynamic var dwellSummary: RealmWifiDwellSummary?

  override static func primaryKey() -> String? {
    return "key"
  }

  override class func shouldIncludeInDefaultSchema() -> Bool {
    return false
  }
}

internal final class RealmBounds: Object {
  dynamic var id: String = ""
  dynamic var type: String = ""
  dynamic var start: Date?
  dynamic var startWindow: Double = 0
  dynamic var startConfidence: Double = 0
  dynamic var end: Date?
  dynamic var endWindow: Double = 0
  dynamic var endConfidence: Double = 0

  override static func primaryKey() -> String? {
    return "id"
  }

  override class func shouldIncludeInDefaultSchema() -> Bool {
    return false
  }
}

internal class RealmContextState: Object {
  dynamic var name: String = ""
  dynamic var bounds: RealmBounds?
  dynamic var confidence: Double = 0

  override static func primaryKey() -> String? {
    return "name"
  }

  override class func shouldIncludeInDefaultSchema() -> Bool {
    return false
  }
}

internal final class RealmPlaceContextState: RealmContextState {
  dynamic var placeId: String = ""
  dynamic var withLocation: Int = 0
  dynamic var placeLocationX: Double = 0
  dynamic var placeLocationY: Double = 0
  dynamic var placeLabel: String?
}

internal final class RealmTripContextState: RealmContextState {
  dynamic var tripId: String = ""
  dynamic var tripMode: String = ""
  dynamic var tripLabel: String?
  dynamic var tripDistance: Double = 0
  dynamic var startId: String = ""
  dynamic var startLocationX: Double = 0
  dynamic var startLocationY: Double = 0
  dynamic var startLabel: String?
  dynamic var endId: String?
  dynamic var endLocationX: Double = 0
  dynamic var endLocationY: Double = 0
  dynamic var endLabel: String?
}

internal final class RealmContextStateCollection: Object {
  dynamic var id: String = ""
  dynamic var created: Date = now
  dynamic var arrival: RealmPlaceContextState?
  dynamic var earlyArrival: RealmPlaceContextState?
  dynamic var normalArrival: RealmPlaceContextState?
  dynamic var lateArrival: RealmPlaceContextState?
  dynamic var departure: RealmPlaceContextState?
  dynamic var earlyDeparture: RealmPlaceContextState?
  dynamic var normalDeparture: RealmPlaceContextState?
  dynamic var lateDeparture: RealmPlaceContextState?
  dynamic var atPlace: RealmPlaceContextState?
  dynamic var atPlaceEarly: RealmPlaceContextState?
  dynamic var atPlaceNormalTime: RealmPlaceContextState?
  dynamic var atPlaceLate: RealmPlaceContextState?
  dynamic var atPlaceNormalDuration: RealmPlaceContextState?
  dynamic var atPlaceLonger: RealmPlaceContextState?
  dynamic var atPlaceRarely: RealmPlaceContextState?
  dynamic var atPlaceSometimes: RealmPlaceContextState?
  dynamic var atPlaceOften: RealmPlaceContextState?
  dynamic var onTrip: RealmTripContextState?
  dynamic var onWifi: RealmContextState?
  dynamic var cell: RealmContextState?
  dynamic var reachable: RealmContextState?
  dynamic var pluggedIn: RealmContextState?
  dynamic var stationary: RealmContextState?
  dynamic var moving: RealmContextState?
  dynamic var walking: RealmContextState?
  dynamic var running: RealmContextState?
  dynamic var cycling: RealmContextState?
  dynamic var automotive: RealmContextState?
  dynamic var weekend: RealmContextState?
  dynamic var morning: RealmContextState?
  dynamic var afternoon: RealmContextState?
  dynamic var evening: RealmContextState?
  dynamic var night: RealmContextState?
  dynamic var foreground: RealmContextState?
  dynamic var background: RealmContextState?

  override static func primaryKey() -> String? {
    return "id"
  }

  override class func shouldIncludeInDefaultSchema() -> Bool {
    return false
  }
}

internal final class RealmContext: Object {
  dynamic var id: String = ""
  dynamic var typeA: String = ""
  dynamic var typeB: String = ""
  dynamic var typeC: String = ""
  dynamic var typeD: String = ""
  dynamic var locationAX: Double = 0
  dynamic var locationAY: Double = 0
  dynamic var locationBX: Double = 0
  dynamic var locationBY: Double = 0
  var conditions = List<RealmCondition>()

  override static func primaryKey() -> String? {
    return "id"
  }

  override class func shouldIncludeInDefaultSchema() -> Bool {
    return false
  }
}

internal final class RealmCondition: Object {
  dynamic var id: String = ""
  dynamic var type: String = ""
  dynamic var count: Int = 0
  dynamic var interval: Double = 0

  override static func primaryKey() -> String? {
    return "id"
  }

  override class func shouldIncludeInDefaultSchema() -> Bool {
    return false
  }
}

internal final class RealmContextHandler: Object {
  dynamic var id: String = ""
  var context = List<RealmContext>()
  dynamic var delay: Double = 0
  dynamic var type: String = ""
  dynamic var remote: Bool = false
  dynamic var updated: Int = 0
  dynamic var start: Date?
  dynamic var matchCount: Int = 0
  dynamic var notifyStartAfter: Date?

  override static func primaryKey() -> String? {
    return "id"
  }

  override class func shouldIncludeInDefaultSchema() -> Bool {
    return false
  }
}

internal final class RealmContextEvent: Object {
  dynamic var id: String = ""
  dynamic var handlerId: String = ""
  dynamic var type: String = ""
  dynamic var created: Date = Date()
  dynamic var bounds: RealmBounds?
  dynamic var pending: Bool = false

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
      "created": created.iso8601
    ]
    if let start = bounds?.start {
      json["start"] = start.iso8601
      let end = bounds?.end ?? now
      json["duration"] = end.timeIntervalSince(start)
    }
    return json
  }
}
