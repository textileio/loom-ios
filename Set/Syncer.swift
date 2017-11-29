import Foundation

internal enum SyncActionType: String {
  case create
  case update
  case delete
}

internal enum SyncableType: String {
  case netLog
}

internal protocol Syncable {
  static var type: SyncableType { get }
  var association: String { get }
  func toString() -> String?
}

internal struct SyncAction: Codable, Equatable {
  let id: String
  let association: String
  let type: String
  let action: String
  let data: String?
  let created: Date
  let sdkVersion: String

  init(id: String = UUID().uuidString, association: String,
       type: String, action: String, data: String?, created: Date = now, sdkVersion: String) {
    self.id = id
    self.association = association
    self.type = type
    self.action = action
    self.data = data
    self.created = created
    self.sdkVersion = sdkVersion
  }

  func toJSON() -> [String: Any] {
    var json: [String: Any] = [
      "association": association,
      "action": action,
      "type": type,
      "sdk_version": sdkVersion
    ]
    if let data = data {
      json["data"] = data
    }
    return json
  }

  static func ==(lhs: SyncAction, rhs: SyncAction) -> Bool {
    return lhs.id == rhs.id
      && lhs.association == rhs.association
      && lhs.type == rhs.type
      && lhs.action == rhs.action
      && lhs.data == rhs.data
      && lhs.created == rhs.created
      && lhs.sdkVersion == rhs.sdkVersion
  }
}

extension InterpreterLog: Syncable {

  static var type: SyncableType { return .netLog }
  var association: String { return self.id }

  func toString() -> String? {
    var object: [String: Any] = [
      "name": name,
      "created": created.milliseconds,
      "validated": validated
    ]
    let inputObject: [[String: Any]] = input.features.map { feature in
      var featureObject: [String: Any] = [
        "name": feature.name,
        "created": feature.created.milliseconds,
        "header": feature.header,
        "vector": feature.vector,
        "version": feature.version
      ]
      if let association = feature.association {
        featureObject["association"] = association
      }
      return featureObject
    }
    object["input"] = inputObject
    if let output = output {
      var outputObject: [String: Any] = [
        "name": output.name,
        "created": output.created.milliseconds,
        "header": output.header,
        "vector": output.vector,
        "version": output.version
      ]
      if let association = output.association {
        outputObject["association"] = association
      }
      object["output"] = outputObject
    }
    if let correction = correction {
      var correctionObject: [String: Any] = [
        "name": correction.name,
        "created": correction.created.milliseconds,
        "header": correction.header,
        "vector": correction.vector,
        "version": correction.version
      ]
      if let association = correction.association {
        correctionObject["association"] = association
      }
      object["correction"] = correctionObject
    }

    guard let data = try? JSONSerialization.data(withJSONObject: object, options: []) else { return nil }
    return String(data: data, encoding: .utf8)
  }
}

internal struct Syncer {
  let queue: PersistentQueue<SyncAction>
  let persistant: Bool

  init(queue: PersistentQueue<SyncAction>, persistant: Bool) {
    self.queue = queue
    self.persistant = persistant
  }

  private static func action(_ actionType: SyncActionType, _ view: Syncable, _ type: SyncableType) -> SyncAction {
    let data: String?
    switch actionType {
    case .create, .update:
      data = view.toString()
    default:
      data = nil
    }
    return SyncAction(
      association: view.association,
      type: type.rawValue,
      action: actionType.rawValue,
      data: data,
      sdkVersion: SetSDK.instance.version
    )
  }

  func write<C: Syncable>(update: SketchUpdate<C>) {
    guard persistant else { return }
    queue.enqueue(items: update.added.map { Syncer.action(.create, $0, C.type) })
    queue.enqueue(items: update.changed.map { Syncer.action(.update, $0, C.type) })
    queue.enqueue(items: update.removed.map { Syncer.action(.delete, $0, C.type) })
  }
}
