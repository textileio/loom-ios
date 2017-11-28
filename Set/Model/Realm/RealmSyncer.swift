import Foundation
import RealmSwift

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

internal final class SyncAction: Object {
  @objc dynamic var id: String = UUID().uuidString
  @objc dynamic var association: String = ""
  @objc dynamic var type: String = ""
  @objc dynamic var action: String = ""
  @objc dynamic var data: String?
  @objc dynamic var created: Date = now
  @objc dynamic var sdkVersion: String = ""

  override static func primaryKey() -> String? {
    return "id"
  }

  override class func shouldIncludeInDefaultSchema() -> Bool {
    return false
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
    if let validationData = validationData {
      object["validation_data"] = validationData
    }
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

internal final class RealmSyncer {
  var realm: Realm
  let persistant: Bool

  init(realm: Realm, persistant: Bool) {
    self.realm = realm
    self.persistant = persistant
  }

  private static func action(_ actionType: SyncActionType, _ view: Syncable, _ type: SyncableType) -> SyncAction {
    let action = SyncAction()
    action.association = view.association
    action.type = type.rawValue
    action.action = actionType.rawValue
    action.sdkVersion = SetSDK.instance.version
    switch actionType {
    case .create, .update:
      action.data = view.toString()
    default: break
    }
    return action
  }

  func write<C>(_ update: SketchUpdate<C>) where C: Syncable {
    guard persistant else { return }
    try! realm.write {
      update.added.forEach { view in
        realm.add(RealmSyncer.action(.create, view, C.type))
      }
      update.changed.forEach { view in
        realm.add(RealmSyncer.action(.update, view, C.type))
      }
      update.removed.forEach { view in
        realm.add(RealmSyncer.action(.delete, view, C.type))
      }
    }
  }
}
