import Foundation

public struct ContextEvent {
  internal let id: String
  public let type: EventType
  public let handlerId: String
  public let created: Date
  internal let info: [String : [String : Any]]
  internal let sdkVersion: String

  init(id: String = UUID().uuidString,
       type: EventType,
       handlerId: String,
       created: Date,
       info: [String : [String : Any]],
       sdkVersion: String = SetSDK.instance.version) {
    self.id = id
    self.type = type
    self.handlerId = handlerId
    self.created = created
    self.info = info
    self.sdkVersion = sdkVersion
  }
}

internal extension ContextEvent {
  internal func toJSON() -> [String: Any] {
    let typeString: String
    switch type {
    case .start:
      typeString = "start"
    case .end:
      typeString = "end"
    case .data:
      typeString = "data"
    }
    var json: [String: Any] = [
      "id": id,
      "handler_id": handlerId,
      "type": typeString,
      "created": created.iso8601,
      "sdk_version": sdkVersion
    ]
    let rawBounds = type.bounds.rawBounds
    if let start = rawBounds.start {
      json["start"] = start.iso8601
      let end = rawBounds.end ?? now
      json["duration"] = end.timeIntervalSince(start)
    }
    if info.count > 0 {
      json["info"] = info
    }
    return json
  }
}

extension ContextEvent: Equatable {
  public static func ==(lhs: ContextEvent, rhs: ContextEvent) -> Bool {
    return lhs.id == rhs.id
      && lhs.type == rhs.type
      && lhs.handlerId == rhs.handlerId
      && lhs.created == rhs.created
      && lhs.sdkVersion == rhs.sdkVersion
      && NSDictionary(dictionary: lhs.info).isEqual(to: rhs.info)
  }
}

extension ContextEvent: Codable {

  enum Keys: String, CodingKey {
    case id
    case type
    case handlerId
    case created
    case info
    case sdkVersion
  }

  public init(from decoder: Decoder) throws {
    let container = try decoder.container(keyedBy: Keys.self)
    let infoData = try container.decode(Data.self, forKey: .info)
    guard let info = NSKeyedUnarchiver.unarchiveObject(with: infoData) as? [String : [String : Any]] else {
      throw SetError.jsonDecodingError
    }
    self.init(
      id: try container.decode(String.self, forKey: .id),
      type: try container.decode(EventType.self, forKey: .type),
      handlerId: try container.decode(String.self, forKey: .handlerId),
      created: try container.decode(Date.self, forKey: .created),
      info: info,
      sdkVersion: try container.decode(String.self, forKey: .sdkVersion)
    )
  }

  public func encode(to encoder: Encoder) throws {
    var container = encoder.container(keyedBy: Keys.self)
    try container.encode(id, forKey: .id)
    try container.encode(type, forKey: .type)
    try container.encode(handlerId, forKey: .handlerId)
    try container.encode(created, forKey: .created)
    try container.encode(NSKeyedArchiver.archivedData(withRootObject: info), forKey: .info)
    try container.encode(sdkVersion, forKey: .sdkVersion)
  }

}
