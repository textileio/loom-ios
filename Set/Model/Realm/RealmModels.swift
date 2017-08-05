import Foundation
import RealmSwift
import Realm

let baseRealmConfig = Realm.Configuration(
  schemaVersion: 10,
  migrationBlock: { migration, oldSchemaVersion in
    if oldSchemaVersion < 1 {
      migration.deleteData(forType: RealmSetTransitionState.className())
    }
    if oldSchemaVersion < 2 {
      migration.deleteData(forType: Token.className())
    }
    if oldSchemaVersion < 3 {
      migration.deleteData(forType: RealmHistogram.className())
    }
    if oldSchemaVersion < 4 {
      migration.deleteData(forType: RealmSetTransitionState.className())
      migration.deleteData(forType: RealmBin.className())
      migration.deleteData(forType: RealmHistogram.className())
      migration.deleteData(forType: RealmPlace.className())
      migration.deleteData(forType: RealmTransition.className())
    }
    if oldSchemaVersion < 5 {
      migration.enumerateObjects(ofType: RealmPlace.className(), { old, new in
        let lastUpdate = old!["lastUpdate"] as! Date
        new!["createdAt"] = lastUpdate
      })
    }
    if oldSchemaVersion < 6 {
      migration.enumerateObjects(ofType: RealmPoint.className(), { _, new in
        new!["altitude"] = 0.0
        new!["horizontalAccuracy"] = 0.0
        new!["verticalAccuracy"] = 0.0
        new!["course"] = 0.0
        new!["speed"] = 0.0
      })
    }
    if oldSchemaVersion < 7 {
      migration.enumerateObjects(ofType: SyncAction.className(), { _, new in
        new!["created"] = Date()
      })
    }
    if oldSchemaVersion < 8 {
      migration.enumerateObjects(ofType: RealmPlace.className(), { _, new in
        new!["varianceX"] = 0.0
        new!["varianceY"] = 0.0
        new!["latestPointCovariance"] = 0.0
      })
      migration.enumerateObjects(ofType: RealmPoint.className(), { _, new in
        new!["filteredLongitude"] = 0.0
        new!["filteredLatitude"] = 0.0
        new!["covariance"] = 0.0
        new!["activityOriginLongitude"] = 0.0
        new!["activityOriginLatitude"] = 0.0
        new!["activityLength"] = 0.0
        new!["suitability"] = 0
      })
    }
    if oldSchemaVersion < 9 {
      migration.enumerateObjects(ofType: RealmPlace.className(), { _, new in
        new!["label"] = nil
      })
    }
    if oldSchemaVersion < 10 {
      migration.enumerateObjects(ofType: RealmPoint.className(), { _, new in
        new!["type"] = "unknown"
        new!["timestamp2"] = nil
      })

      // TODO: Do we try to migrate this data to LocationState?
      // Issue #178
      migration.deleteData(forType: RealmSetTransitionState.className())
      migration.enumerateObjects(ofType: RealmHistogram.className(), { old, new in
        let offset = old!["offset"] as! Int
        let timeZone = TimeZone(secondsFromGMT: offset)!
        new!["timeZone"] = timeZone.identifier
      })
    }
  },
  objectTypes: [
    Token.self,
    RealmUserInfo.self,
    RealmPoint.self,
    RealmPlace.self,
    RealmBin.self,
    RealmHistogram.self,
    RealmTransition.self,
    RealmSetTransitionState.self,
    RealmSetBooleanStatus.self,
    RealmFeature.self,
    RealmFeatureCollection.self,
    RealmNetLog.self,
    RealmLayerData.self,
    RealmOptimizerData.self,
    RealmTripSummary.self,
    RealmDwellSummary.self,
    RealmActivityRecord.self,
    RealmTripRoute.self,
    RealmTripActivities.self,
    RealmState.self,
    RealmContextState.self,
    RealmPlaceContextState.self,
    RealmTripContextState.self,
    RealmContextStateCollection.self,
    RealmContext.self,
    RealmContextHandler.self,
    SyncAction.self
  ]
)

class Token: Object {
  dynamic var accessToken: String = ""
  dynamic var accessTokenExpiration: Date = Date()
  dynamic var refreshToken: String = ""
  dynamic var refreshTokenExpiration: Date = Date()
  dynamic var subjectId: String = ""
  dynamic var scope: String = TokenScope.none.rawValue
  
  override static func primaryKey() -> String? {
    return "scope"
  }

  override class func shouldIncludeInDefaultSchema() -> Bool {
    return false
  }

  func isValidForSubjectId(_ subjectId: String) -> Bool {
    return subjectId == self.subjectId && accessTokenExpiration.compare(Date()) == .orderedDescending
  }
}

enum TokenScope: String {
  case none
  case client
  case user
}

class TokenData {
  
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

class RealmUserInfo: Object {
  static let keyValue = "user_info"
  dynamic var key: String = RealmUserInfo.keyValue
  dynamic var lastSeen: Date = Date()

  override static func primaryKey() -> String? {
    return "key"
  }

  override class func shouldIncludeInDefaultSchema() -> Bool {
    return false
  }
}

class RealmPoint: Object {
  dynamic var id: String = ""
  dynamic var type: String = ""
  dynamic var longitude: Double = 0
  dynamic var latitude: Double = 0
  dynamic var altitude: Double = 0
  dynamic var horizontalAccuracy: Double = 0
  dynamic var verticalAccuracy: Double = 0
  dynamic var course: Double = 0
  dynamic var speed: Double = 0
  dynamic var timestamp: Date = Date()
  dynamic var timestamp2: Date?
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

class RealmPlace: Object {
  dynamic var id: String = ""
  dynamic var count: Int = 1
  dynamic var mass: Double = 0.0
  dynamic var medianX: Double = 0.0
  dynamic var medianY: Double = 0.0
  dynamic var rawMedianX: Double = 0.0
  dynamic var rawMedianY: Double = 0.0
  dynamic var neighborId: String = ""
  dynamic var distToNeighbor: Double = 0.0
  dynamic var createdAt = Date()
  dynamic var lastUpdate = Date()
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

class RealmBin: Object {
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

class RealmHistogram: Object {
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

class RealmTransition: Object {
  dynamic var id: String = ""
  dynamic var leftId: String = ""
  dynamic var rightId: String = ""
  dynamic var count: Int = 1
  dynamic var between: Double = 0.0
  dynamic var lastObserved: Date = Date()
  dynamic var parentId: String = ""

  override static func primaryKey() -> String? {
    return "id"
  }

  override class func shouldIncludeInDefaultSchema() -> Bool {
    return false
  }
}

class RealmSetTransitionState: Object {
  dynamic var id: String?
  /// -1 == unknown, 0 == at known state, 1 == between known state
  dynamic var type: Int = -1
  dynamic var start: Date = Date()
  dynamic var end: Date = Date()
  dynamic var offset: Int = TimeZone.current.secondsFromGMT()

  override static func primaryKey() -> String? {
    return "type"
  }

  override class func shouldIncludeInDefaultSchema() -> Bool {
    return false
  }
}

class RealmSetBooleanStatus: Object {
  dynamic var id: String = ""
  dynamic var status: Bool = false

  override static func primaryKey() -> String? {
    return "id"
  }

  override class func shouldIncludeInDefaultSchema() -> Bool {
    return false
  }
}

class RealmFeature: Object {
  dynamic var id: String = ""
  dynamic var name: String = ""
  dynamic var created: Date = Date()
  dynamic var header: Data = Data()
  dynamic var values: Data = Data()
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

class RealmFeatureCollection: Object {
  dynamic var id: String = ""
  var features = List<RealmFeature>()
  dynamic var created: Date = Date()

  override static func primaryKey() -> String? {
    return "id"
  }

  override class func shouldIncludeInDefaultSchema() -> Bool {
    return false
  }
}

class RealmNetLog: Object {
  dynamic var id: String = ""
  dynamic var name: String = ""
  dynamic var created: Date = Date()
  dynamic var input: RealmFeatureCollection?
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

class RealmLayerData: Object {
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

class RealmOptimizerData: Object {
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

class RealmTripSummary: Object {
  static let keyValue = "trip_summary"
  dynamic var key: String = RealmTripSummary.keyValue
  dynamic var previousDwell: RealmDwellSummary?
  dynamic var beginTimestamp: Date = Date()
  dynamic var beginPlace: RealmPlace?
  dynamic var endTimestamp: Date = Date()
  dynamic var endPlace: RealmPlace?
  var route = List<RealmPoint>()
  dynamic var distance: Double = 0
  dynamic var primaryMode: Int = -1

  override static func primaryKey() -> String? {
    return "key"
  }

  override class func shouldIncludeInDefaultSchema() -> Bool {
    return false
  }
}

class RealmDwellSummary: Object {
  static let keyValue = "dwell_summary"
  dynamic var key: String = RealmDwellSummary.keyValue
  dynamic var beginTimestamp: Date = Date()
  dynamic var place: RealmPlace?
  dynamic var endTimestamp: Date = Date()

  override static func primaryKey() -> String? {
    return "key"
  }

  override class func shouldIncludeInDefaultSchema() -> Bool {
    return false
  }
}

class RealmActivityRecord: Object {
  dynamic var id: String = ""
  dynamic var stationary = false
  dynamic var walking = false
  dynamic var running = false
  dynamic var automotive = false
  dynamic var cycling = false
  dynamic var unknown = false
  dynamic var timestamp: Date = Date()
  dynamic var confidence: Int = -1
  dynamic var synced: Bool = false

  override static func primaryKey() -> String? {
    return "id"
  }

  override class func shouldIncludeInDefaultSchema() -> Bool {
    return false
  }
}

class RealmTripRoute: Object {
  static let keyValue = "trip_route"
  dynamic var key: String = RealmTripRoute.keyValue
  var points = List<RealmPoint>()

  override static func primaryKey() -> String? {
    return "key"
  }

  override class func shouldIncludeInDefaultSchema() -> Bool {
    return false
  }
}

class RealmTripActivities: Object {
  static let keyValue = "trip_activities"
  dynamic var key: String = RealmTripActivities.keyValue
  var records = List<RealmActivityRecord>()

  override static func primaryKey() -> String? {
    return "key"
  }

  override class func shouldIncludeInDefaultSchema() -> Bool {
    return false
  }
}

class RealmState: Object {
  static let keyValue = "location_state"
  dynamic var key: String = RealmState.keyValue
  dynamic var type: String = ""
  dynamic var begin: Date?
  dynamic var cluster: RealmPlace?
  dynamic var tripSummary: RealmTripSummary?
  dynamic var dwellSummary: RealmDwellSummary?

  override static func primaryKey() -> String? {
    return "key"
  }

  override class func shouldIncludeInDefaultSchema() -> Bool {
    return false
  }
}

class RealmContextState: Object {
  dynamic var name: String = ""
  dynamic var boundsType: String = ""
  dynamic var boundsStart: Date?
  dynamic var boundsStartWindow: Double = 0
  dynamic var boundsStartCondifence: Double = 0
  dynamic var boundsEnd: Date?
  dynamic var boundsEndWindow: Double = 0
  dynamic var boundsEndCondifence: Double = 0
  dynamic var confidence: Double = 0

  override static func primaryKey() -> String? {
    return "name"
  }

  override class func shouldIncludeInDefaultSchema() -> Bool {
    return false
  }
}

class RealmPlaceContextState: RealmContextState {
  dynamic var placeId: String = ""
  dynamic var placeLocationX: Double = 0
  dynamic var placeLocationY: Double = 0
  dynamic var placeLabel: String?
}

class RealmTripContextState: RealmContextState {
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

class RealmContextStateCollection: Object {
  dynamic var id: String = ""
  dynamic var created: Date = Date()
  dynamic var arrival: RealmPlaceContextState?
  dynamic var departure: RealmPlaceContextState?
  dynamic var trip: RealmTripContextState?
  dynamic var wifi: RealmContextState?
  dynamic var cell: RealmContextState?
  dynamic var reachable: RealmContextState?
  dynamic var pluggedIn: RealmContextState?
  dynamic var stationary: RealmContextState?
  dynamic var moving: RealmContextState?
  dynamic var walking: RealmContextState?
  dynamic var running: RealmContextState?
  dynamic var cycling: RealmContextState?
  dynamic var automotive: RealmContextState?

  override static func primaryKey() -> String? {
    return "id"
  }

  override class func shouldIncludeInDefaultSchema() -> Bool {
    return false
  }
}

class RealmContext: Object {
  dynamic var id: String = ""
  dynamic var typeA: String = ""
  dynamic var typeB: String = ""
  dynamic var typeC: String = ""
  dynamic var typeD: String = ""
  dynamic var locationAX: Double = 0
  dynamic var locationAY: Double = 0
  dynamic var locationBX: Double = 0
  dynamic var locationBY: Double = 0

  override static func primaryKey() -> String? {
    return "id"
  }

  override class func shouldIncludeInDefaultSchema() -> Bool {
    return false
  }
}

class RealmContextHandler: Object {
  dynamic var id: String = ""
  var context = List<RealmContext>()
  dynamic var delay: Double = 0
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
