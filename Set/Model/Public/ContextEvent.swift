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
