import Foundation
import RealmSwift
import Realm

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
  case none = "none"
  case client = "client"
  case user = "user"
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

class RealmPoint: Object {
  dynamic public var id: String = UUID().uuidString
  dynamic public var longitude: Double = 0
  dynamic public var latitude: Double = 0
  dynamic public var activityType: Int = 0
  dynamic public var datetime: Date = Date()
  dynamic public var timestamp: String = ""
  
  override static func primaryKey() -> String? {
    return "id"
  }

  override class func shouldIncludeInDefaultSchema() -> Bool {
    return false
  }

  convenience init(longitude: Double, latitude: Double, activityType: Int, datetime: Date) {
    self.init()
    self.longitude = longitude
    self.latitude = latitude
    self.activityType = activityType
    self.datetime = datetime
    self.timestamp = datetime.iso8601
  }

  func toJSON() -> [String: Any] {
    return [
      "geometry": [
        "coordinates": [longitude, latitude],
        "type": "Point"
      ],
      "properties": [
        "activity_type": activityType,
        "timestamp": timestamp
      ],
      "type": "Feature"
    ]
  }
}

class RealmPlace: Object {
  dynamic public var id: String = ""
  dynamic public var count: Int = 1
  dynamic public var mass: Double = 0.0
  dynamic public var medianX: Double = 0.0
  dynamic public var medianY: Double = 0.0
  dynamic public var rawMedianX: Double = 0.0
  dynamic public var rawMedianY: Double = 0.0
  dynamic public var neighborId: String = ""
  dynamic public var distToNeighbor: Double = 0.0
  dynamic public var lastUpdate: Date = Date()
  dynamic public var predictedParent: String? = nil
  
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
  dynamic var offset: Int = TimeZone.current.secondsFromGMT()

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
  dynamic var id: String? = nil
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
