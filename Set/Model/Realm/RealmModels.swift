import Foundation
import RealmSwift
import Realm

let baseRealmConfig = Realm.Configuration(
  schemaVersion: 99,
  migrationBlock: { migration, oldSchemaVersion in
    // We haven’t migrated anything yet, so oldSchemaVersion == 0
    if (oldSchemaVersion < 99) {
      // Nothing to do!
      // Realm will automatically detect new properties and removed properties
      // And will update the schema on disk automatically
    }
  },
  deleteRealmIfMigrationNeeded: false,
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
    RealmCycle.self,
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
    SyncAction.self,
    StreamData.self
  ]
)

internal final class Token: Object {
  @objc dynamic var accessToken: String = ""
  @objc dynamic var accessTokenExpiration: Date = now
  @objc dynamic var refreshToken: String = ""
  @objc dynamic var refreshTokenExpiration: Date = now
  @objc dynamic var subjectId: String = ""
  @objc dynamic var scope: String = TokenScope.none.rawValue
  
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
  @objc dynamic var key: String = RealmUserInfo.keyValue

  @objc dynamic var deviceToken: String?
  @objc dynamic var lastSeen: Date?
  @objc dynamic var motionActivityEnabled = false
  @objc dynamic var userName: String?

  override static func primaryKey() -> String? {
    return "key"
  }

  override class func shouldIncludeInDefaultSchema() -> Bool {
    return false
  }
}

internal final class RealmWifiLocation: Object {
  @objc dynamic var locationId: String = ""
  @objc dynamic var id: String = ""
  @objc dynamic var bssid: String = ""
  @objc dynamic var ssid: String = ""
  @objc dynamic var clusterId: String?
  @objc dynamic var recordDate: Date = now

  override static func primaryKey() -> String? {
    return "locationId"
  }

  override class func shouldIncludeInDefaultSchema() -> Bool {
    return false
  }
}

internal final class RealmWifiVisitsEvent: Object {
  @objc dynamic var id: String = UUID().uuidString
  @objc dynamic var bssid: String = ""
  @objc dynamic var ssid: String = ""
  @objc dynamic var event: String = ""
  @objc dynamic var timestamp: Date = now
  @objc dynamic var secondaryTimestamp: Date?

  override static func primaryKey() -> String? {
    return "id"
  }

  override class func shouldIncludeInDefaultSchema() -> Bool {
    return false
  }
}

internal final class RealmWifiRecord: Object {
  @objc dynamic var key: String = ""
  @objc dynamic var id: String = ""
  @objc dynamic var bssid: String = ""
  @objc dynamic var ssid: String = ""
  @objc dynamic var recordDate: Date = now

  override static func primaryKey() -> String? {
    return "key"
  }

  override class func shouldIncludeInDefaultSchema() -> Bool {
    return false
  }
}

internal final class RealmPoint: Object {
  @objc dynamic var id: String = ""
  @objc dynamic var recordTime: Date = now
  @objc dynamic var type: String = ""
  @objc dynamic var longitude: Double = 0
  @objc dynamic var latitude: Double = 0
  @objc dynamic var altitude: Double = 0
  @objc dynamic var horizontalAccuracy: Double = 0
  @objc dynamic var verticalAccuracy: Double = 0
  @objc dynamic var course: Double = 0
  @objc dynamic var speed: Double = 0
  @objc dynamic var timestamp: Date = now
  @objc dynamic var timestamp2: Date?

  override static func primaryKey() -> String? {
    return "id"
  }

  override class func shouldIncludeInDefaultSchema() -> Bool {
    return false
  }
}

internal final class RealmPlace: Object {
  @objc dynamic var id: String = ""
  @objc dynamic var count: Int = 1
  @objc dynamic var mass: Double = 0.0
  @objc dynamic var medianX: Double = 0.0
  @objc dynamic var medianY: Double = 0.0
  @objc dynamic var rawMedianX: Double = 0.0
  @objc dynamic var rawMedianY: Double = 0.0
  @objc dynamic var neighborId: String = ""
  @objc dynamic var distToNeighbor: Double = 0.0
  @objc dynamic var createdAt = now
  @objc dynamic var lastUpdate = now
  @objc dynamic var predictedParent: String?
  @objc dynamic var varianceX: Double = 0.0
  @objc dynamic var varianceY: Double = 0.0
  @objc dynamic var latestPointCovariance: Double = 0.0
  @objc dynamic var label: String?

  override static func primaryKey() -> String? {
    return "id"
  }

  override class func shouldIncludeInDefaultSchema() -> Bool {
    return false
  }
}

internal final class RealmLabel: Object {
  @objc dynamic var id: String = ""
  @objc dynamic var text: String = ""
  @objc dynamic var association: String = ""
  @objc dynamic var updated: Date = now
  @objc dynamic var created: Date = now

  override static func primaryKey() -> String? {
    return "id"
  }

  override class func shouldIncludeInDefaultSchema() -> Bool {
    return false
  }
}

internal final class RealmCycle: Object {
  @objc dynamic var id: String = ""
  @objc dynamic var association: String = ""
  @objc dynamic var initialAssociation: String = ""
  @objc dynamic var states: Data = Data()
  @objc dynamic var offsets: Data = Data()
  @objc dynamic var observations: Int = 0
  @objc dynamic var duration: Double = 0.0
  @objc dynamic var closed: Bool = false
  @objc dynamic var updated: Date = now
  @objc dynamic var created: Date = now
  @objc dynamic var start: Date = now
  @objc dynamic var weekends: Bool = false
  @objc dynamic var weekdays: Bool = false

  override static func primaryKey() -> String? {
    return "id"
  }

  override class func shouldIncludeInDefaultSchema() -> Bool {
    return false
  }
}

internal final class RealmBin: Object {
  @objc dynamic var id: String = ""
  @objc dynamic var center: Double = 0.0
  @objc dynamic var count: Int = 1
  @objc dynamic var bucketId: String = ""
  @objc dynamic var parentId: String = ""

  override static func primaryKey() -> String? {
    return "id"
  }

  override class func shouldIncludeInDefaultSchema() -> Bool {
    return false
  }
}

internal final class RealmHistogram: Object {
  @objc dynamic var id: String = ""
  @objc dynamic var association: String?
  @objc dynamic var kmax: Int = 48
  @objc dynamic var domainMin: Double = Double.greatestFiniteMagnitude
  @objc dynamic var domainMax: Double = Double.leastNormalMagnitude
  @objc dynamic var isWeighted: Bool = false
  @objc dynamic var isGrowable: Bool = true
  @objc dynamic var type: Int = 0
  @objc dynamic var timeZone: String = "GMT"

  override static func primaryKey() -> String? {
    return "id"
  }

  override class func shouldIncludeInDefaultSchema() -> Bool {
    return false
  }
}

internal final class RealmTransition: Object {
  @objc dynamic var id: String = ""
  @objc dynamic var leftId: String = ""
  @objc dynamic var rightId: String = ""
  @objc dynamic var count: Int = 1
  @objc dynamic var between: Double = 0.0
  @objc dynamic var lastObserved: Date = now
  @objc dynamic var parentId: String = ""

  override static func primaryKey() -> String? {
    return "id"
  }

  override class func shouldIncludeInDefaultSchema() -> Bool {
    return false
  }
}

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
  static let idKey = "event_context_data"

  @objc dynamic var id: String = RealmEventContextData.idKey
  @objc dynamic var contexts: Data?
  @objc dynamic var version: Int = 0

  override static func primaryKey() -> String? {
    return "id"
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

internal final class RealmGPSTripSummary: Object {
  static let keyValue = "trip_summary"
  @objc dynamic var key: String = RealmGPSTripSummary.keyValue
  @objc dynamic var previousDwell: RealmGPSDwellSummary?
  @objc dynamic var beginTimestamp: Date = now
  @objc dynamic var beginPlace: RealmPlace?
  @objc dynamic var endTimestamp: Date = now
  @objc dynamic var endPlace: RealmPlace?
  @objc dynamic var distance: Double = 0
  @objc dynamic var primaryMode: Int = -1

  override static func primaryKey() -> String? {
    return "key"
  }

  override class func shouldIncludeInDefaultSchema() -> Bool {
    return false
  }
}

internal final class RealmGPSDwellSummary: Object {
  static let keyValue = "dwell_summary"
  @objc dynamic var key: String = RealmGPSDwellSummary.keyValue
  @objc dynamic var beginTimestamp: Date = now
  @objc dynamic var place: RealmPlace?
  @objc dynamic var endTimestamp: Date = now

  override static func primaryKey() -> String? {
    return "key"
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

internal final class RealmState: Object {
  static let keyValue = "location_state"
  @objc dynamic var key: String = RealmState.keyValue
  @objc dynamic var type: String = ""
  @objc dynamic var begin: Date?
  @objc dynamic var cluster: RealmPlace?
  @objc dynamic var tripSummary: RealmGPSTripSummary?
  @objc dynamic var dwellSummary: RealmGPSDwellSummary?

  override static func primaryKey() -> String? {
    return "key"
  }

  override class func shouldIncludeInDefaultSchema() -> Bool {
    return false
  }
}

internal final class RealmWifiTripSummary: Object {
  static let keyValue = "wifi_trip_summary"
  @objc dynamic var key: String = RealmWifiTripSummary.keyValue
  @objc dynamic var previousDwell: RealmWifiDwellSummary?
  @objc dynamic var beginTimestamp: Date = now
  @objc dynamic var beginLocation: RealmWifiLocation?
  @objc dynamic var endTimestamp: Date = now
  @objc dynamic var endLocation: RealmWifiLocation?

  override static func primaryKey() -> String? {
    return "key"
  }

  override class func shouldIncludeInDefaultSchema() -> Bool {
    return false
  }
}

internal final class RealmWifiDwellSummary: Object {
  static let keyValue = "wifi_dwell_summary"
  @objc dynamic var key: String = RealmWifiDwellSummary.keyValue
  @objc dynamic var beginTimestamp: Date = now
  @objc dynamic var location: RealmWifiLocation?
  @objc dynamic var endTimestamp: Date = now

  override static func primaryKey() -> String? {
    return "key"
  }

  override class func shouldIncludeInDefaultSchema() -> Bool {
    return false
  }
}

internal final class RealmWifiState: Object {
  static let keyValue = "wifi_location_state"
  @objc dynamic var key: String = RealmWifiState.keyValue
  @objc dynamic var type: String = ""
  @objc dynamic var begin: Date?
  @objc dynamic var location: RealmWifiLocation?
  @objc dynamic var tripSummary: RealmWifiTripSummary?
  @objc dynamic var dwellSummary: RealmWifiDwellSummary?

  override static func primaryKey() -> String? {
    return "key"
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

internal class RealmContextState: Object {
  @objc dynamic var name: String = ""
  @objc dynamic var bounds: RealmBounds?
  @objc dynamic var confidence: Double = 0

  override static func primaryKey() -> String? {
    return "name"
  }

  override class func shouldIncludeInDefaultSchema() -> Bool {
    return false
  }
}

internal final class RealmPlaceContextState: RealmContextState {
  @objc dynamic var placeId: String = ""
  @objc dynamic var placeLocationX: Double = 0
  @objc dynamic var placeLocationY: Double = 0
  @objc dynamic var placeLabel: String?
}

internal final class RealmTripContextState: RealmContextState {
  @objc dynamic var tripId: String = ""
  @objc dynamic var tripMode: String = ""
  @objc dynamic var tripLabel: String?
  @objc dynamic var tripDistance: Double = 0
  @objc dynamic var startId: String = ""
  @objc dynamic var startLocationX: Double = 0
  @objc dynamic var startLocationY: Double = 0
  @objc dynamic var startLabel: String?
  @objc dynamic var endId: String?
  @objc dynamic var endLocationX: Double = 0
  @objc dynamic var endLocationY: Double = 0
  @objc dynamic var endLabel: String?
}

// Note: home and work cycles are intentionally absent from the persisted collection
// because the bounds will always be in the future from now.
internal final class RealmContextStateCollection: Object {
  @objc dynamic var id: String = ""
  @objc dynamic var created: Date = now
  @objc dynamic var arrival: RealmPlaceContextState?
  @objc dynamic var earlyArrival: RealmPlaceContextState?
  @objc dynamic var normalArrival: RealmPlaceContextState?
  @objc dynamic var lateArrival: RealmPlaceContextState?
  @objc dynamic var arrivedAtRarely: RealmPlaceContextState?
  @objc dynamic var arrivedAtSometimes: RealmPlaceContextState?
  @objc dynamic var arrivedAtOften: RealmPlaceContextState?
  @objc dynamic var departure: RealmPlaceContextState?
  @objc dynamic var earlyDeparture: RealmPlaceContextState?
  @objc dynamic var normalDeparture: RealmPlaceContextState?
  @objc dynamic var lateDeparture: RealmPlaceContextState?
  @objc dynamic var departedFromRarely: RealmPlaceContextState?
  @objc dynamic var departedFromSometimes: RealmPlaceContextState?
  @objc dynamic var departedFromOften: RealmPlaceContextState?
  @objc dynamic var atPlace: RealmPlaceContextState?
  @objc dynamic var atPlaceEarly: RealmPlaceContextState?
  @objc dynamic var atPlaceNormalTime: RealmPlaceContextState?
  @objc dynamic var atPlaceLate: RealmPlaceContextState?
  @objc dynamic var atPlaceNormalDuration: RealmPlaceContextState?
  @objc dynamic var atPlaceLonger: RealmPlaceContextState?
  @objc dynamic var atPlaceRarely: RealmPlaceContextState?
  @objc dynamic var atPlaceSometimes: RealmPlaceContextState?
  @objc dynamic var atPlaceOften: RealmPlaceContextState?
  @objc dynamic var onTrip: RealmTripContextState?
  @objc dynamic var onWifi: RealmContextState?
  @objc dynamic var cell: RealmContextState?
  @objc dynamic var reachable: RealmContextState?
  @objc dynamic var pluggedIn: RealmContextState?
  @objc dynamic var stationary: RealmContextState?
  @objc dynamic var moving: RealmContextState?
  @objc dynamic var walking: RealmContextState?
  @objc dynamic var running: RealmContextState?
  @objc dynamic var cycling: RealmContextState?
  @objc dynamic var automotive: RealmContextState?
  @objc dynamic var weekend: RealmContextState?
  @objc dynamic var morning: RealmContextState?
  @objc dynamic var afternoon: RealmContextState?
  @objc dynamic var evening: RealmContextState?
  @objc dynamic var night: RealmContextState?
  @objc dynamic var foreground: RealmContextState?
  @objc dynamic var background: RealmContextState?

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
      "created": created.iso8601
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
