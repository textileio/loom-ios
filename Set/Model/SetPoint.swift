import RealmSwift

class SetPoint: Object {
  dynamic var cluster_id: String = ""
  dynamic var longitude: Double = 0
  dynamic var accuracy: Double = 0
  dynamic var latitude: Double = 0
  dynamic var motionType: Int = 1
  dynamic var speed: Double = 0
  dynamic var datetime: Date = Date()
  dynamic var timestamp: String = ""
  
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
  // swiftlint:enable function_parameter_count
  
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
