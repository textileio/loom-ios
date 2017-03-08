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
  
  func isValidForSubjectId(_ subjectId: String) -> Bool {
    return subjectId == self.subjectId && accessTokenExpiration.compare(Date()) == .orderedDescending
  }
  
  init(accessToken: String, accessTokenExpiration: Date, refreshToken: String, refreshTokenExpiration: Date, subjectId: String) {
    self.accessToken = accessToken
    self.accessTokenExpiration = accessTokenExpiration
    self.refreshToken = refreshToken
    self.refreshTokenExpiration = refreshTokenExpiration
    self.subjectId = subjectId
    super.init()
  }
  
  required init() {
    fatalError("init() has not been implemented")
  }
  
  required init(realm: RLMRealm, schema: RLMObjectSchema) {
    fatalError("init(realm:schema:) has not been implemented")
  }
  
  required init(value: Any, schema: RLMSchema) {
    fatalError("init(value:schema:) has not been implemented")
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

class RealmAppData: Object {
  dynamic var lastAppTokenVerification: Date? // TODO: Remove this i think
  dynamic var clientToken: String?
  dynamic var clientTokenExpiration: Date?
  dynamic var clientRefreshToken: String?
  dynamic var userToken: String?
  dynamic var userTokenExpiration: Date?
  dynamic var userRefreshToken: String?
  
  func invalidateClientToken() throws {
    try self.realm?.write {
      self.clientToken = nil
      self.clientTokenExpiration = nil
      self.clientRefreshToken = nil
    }
  }
  
  func invalidateUserToken() throws {
    try self.realm?.write {
      self.userToken = nil
      self.userTokenExpiration = nil
      self.userRefreshToken = nil
    }
  }
  
  func invalidateAllTokens() throws {
    try invalidateClientToken()
    try invalidateUserToken()
  }
}

public class RealmPoint: Object {
  dynamic public var id: String = UUID().uuidString
  dynamic public var longitude: Double = 0
  dynamic public var latitude: Double = 0
  dynamic public var activityType: Int = 0
  dynamic public var datetime: Date = Date()
  dynamic public var timestamp: String = ""
  
  override public static func primaryKey() -> String? {
    return "id"
  }

  convenience public init(longitude: Double, latitude: Double, activityType: Int, datetime: Date) {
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

public class RealmPlace: Object {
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
  
  override public static func primaryKey() -> String? {
    return "id"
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
}

class RealmHistogram: Object {
  dynamic var id: String = ""
  dynamic var association: String?
  dynamic var kmax: Int = 48
  dynamic var domainMin: Double = DBL_MAX
  dynamic var domainMax: Double = DBL_MIN
  dynamic var isWeighted: Bool = false
  dynamic var isGrowable: Bool = true
  dynamic var type: Int = 0

  override static func primaryKey() -> String? {
    return "id"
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
}

class RealmSetTransitionState: Object {
  dynamic var id: String? = nil
  /// -1 == unknown, 0 == at known state, 1 == between known state
  dynamic var type: Int = -1
  dynamic var start: Date = Date()
  dynamic var end: Date = Date()

  override static func primaryKey() -> String? {
    return "id"
  }
}
