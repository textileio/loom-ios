import Foundation
import RealmSwift

public class SetPoint: Object {
  dynamic public var cluster_id: String = ""
  dynamic public var longitude: Double = 0
  dynamic public var accuracy: Double = 0
  dynamic public var latitude: Double = 0
  dynamic public var motionType: Int = 1
  dynamic public var speed: Double = 0
  dynamic public var datetime: Date = Date()
  dynamic public var timestamp: String = ""
  
  // swiftlint:disable function_parameter_count
  convenience public init(longitude: Double, latitude: Double, accuracy: Double, motionType: Int, speed: Double, datetime: Date) {
    self.init()
    self.longitude = longitude
    self.latitude = latitude
    self.accuracy = accuracy
    self.motionType = motionType
    self.speed = speed
    self.datetime = datetime
    self.timestamp = datetime.iso8601
  }

  func toJSON(withUserId userId: String) -> [String: Any] {
    return [
      "geometry": [
        "coordinates": [longitude, latitude],
        "type": "Point"
      ],
      "properties": [
        "accuracy": accuracy,
        "cluster_id": cluster_id,
        "motion_type": motionType,
        "speed": speed,
        "timestamp": timestamp,
        "user_id": userId
      ],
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
  dynamic var lastUpdate: Double = 0.0
  dynamic var predictedParent: String = ""
}

class RealmBin: Object {
  dynamic var id: String = ""
  dynamic var center: Double = 0.0
  dynamic var count: Int = 1
  dynamic var bucketId: String = ""
  dynamic var parentId: String = ""
}

class RealmHistogram: Object {
  dynamic var id: String = ""
  dynamic var kmax: Int = 48
  dynamic var domainMin: Double = DBL_MAX
  dynamic var domainMax: Double = DBL_MIN
  dynamic var isWeighted: Bool = false
}

class RealmTransition: Object {
  dynamic var id: String = ""
  dynamic var leftId: String = ""
  dynamic var rightId: String = ""
  dynamic var count: Int = 1
  dynamic var parentId: String = ""
}

class RealmSetState: Object {
  /// -1 == unknown, 0 == at known state, 1 == between known state
  dynamic var type: Int = -1
  dynamic var id: String = ""
  dynamic var start: Date = Date()
  dynamic var end: Date = Date()
}
