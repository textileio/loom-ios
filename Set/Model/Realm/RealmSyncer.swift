import Foundation
import RealmSwift
import RxSwift

enum SyncActionType: String {
  case create
  case update
  case delete
}

enum SyncableType: String {
  case transitionLog
  case place
  case netLog
  case wifiLocation
}

protocol Syncable {
  static var type: SyncableType { get }
  var association: String { get }
  func toString() -> String?
}

class SyncAction: Object {
  dynamic var id: String = UUID().uuidString
  dynamic var association: String = ""
  dynamic var type: String = ""
  dynamic var action: String = ""
  dynamic var data: String?
  dynamic var created: Date = Date()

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
      "type": type
    ]
    if let data = data {
      json["data"] = data
    }
    return json
  }
}

extension TransitionLog: Syncable {

  static var type: SyncableType { return .transitionLog }
  var association: String { return self.id }

  func toString() -> String? {
    var object: [String: Any] = [
      "id": id,
      "left_id": leftId,
      "left_start": leftStart.iso8601,
      "left_end": leftEnd.iso8601,
      "left_duration": leftDuration,
      "right_id": rightId,
      "right_start": rightStart.iso8601
    ]
    if let predictedId = predictedId {
      object["predicted_id"] = predictedId
    }
    if let predictedStart = predictedStart {
      object["predicted_start"] = predictedStart.iso8601
    }

    guard let data = try? JSONSerialization.data(withJSONObject: object, options: []) else { return nil }
    return String(data: data, encoding: .utf8)
  }
}

extension Cluster: Syncable {

  static var type: SyncableType { return .place }
  var association: String { return self.id }

  func toString() -> String? {
    var object: [String: Any] = [
      "id": id,
      "count": count,
      "mass": mass,
      "median": median,
      "raw_median": rawMedian,
      "dist_to_neighbor": distToNeighbor,
      "created_at": createdAt.iso8601,
      "last_update": lastUpdate.iso8601,
      "variance": variance,
      "latestPointCovariance": latestPointCovariance
    ]
    if let label = label {
      object["label"] = label
    }
    if let neighborId = neighborId {
      object["neighbor_id"] = neighborId
    }
    if let predictedParent = predictedParent {
      object["predicted_parent"] = predictedParent
    }

    guard let data = try? JSONSerialization.data(withJSONObject: object, options: []) else { return nil }
    return String(data: data, encoding: .utf8)
  }
}

extension SetNetLog: Syncable {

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
        "values": feature.values,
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
        "values": output.values,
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
        "values": correction.values,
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

extension WifiLocation: Syncable {

  static var type: SyncableType { return .wifiLocation }
  var association: String { return self.id }

  func toString() -> String? {
    var object: [String: Any] = [
      "id": id,
      "bssid": bssid,
      "ssid": ssid,
      "last_update": recordDate.iso8601
    ]
    if let clusterId = clusterId {
      object["clusterId"] = clusterId
    }
    if let coordinates = coordinates {
      object["longitude"] = coordinates[0]
      object["latitude"] = coordinates[1]
    }

    guard let data = try? JSONSerialization.data(withJSONObject: object, options: []) else { return nil }
    return String(data: data, encoding: .utf8)
  }
}

struct RealmSyncer {
  var realm: Realm

  init(realm: Realm) {
    self.realm = realm
  }

  private static func action(_ actionType: SyncActionType, _ view: Syncable, _ type: SyncableType) -> SyncAction {
    let action = SyncAction()
    action.association = view.association
    action.type = type.rawValue
    action.action = actionType.rawValue
    switch actionType {
    case .create, .update:
      action.data = view.toString()
    default: break
    }
    return action
  }

  func refresh<C>(actionsFor: C.Type) where C: Syncable, C: Persistable {
    let pending = realm.objects(SyncAction.self).filter { $0.type == C.type.rawValue }
    let deleteAll = SyncAction()
    deleteAll.association = "*"
    deleteAll.type = C.type.rawValue
    deleteAll.action = "delete"
    try! realm.write {
      realm.delete(pending)
      realm.add(deleteAll)
    }
    let views: [C] = realm.objects(C.PersistableType.self).map { C(persisted: $0) }
    if views.count > 0 {
      try! realm.write {
        views.forEach { view in
          realm.add(RealmSyncer.action(.create, view, C.type))
        }
      }
    }
  }

  func writer<C>() -> AnyObserver<SketchUpdate<C>> where C: Syncable {
    return AnyObserver<SketchUpdate<C>> { event in
      switch event {
      case .next(let update):
        try! self.realm.write {
          update.added.forEach { view in
            self.realm.add(RealmSyncer.action(.create, view, C.type))
          }
          update.changed.forEach { view in
            self.realm.add(RealmSyncer.action(.update, view, C.type))
          }
          update.removed.forEach { view in
            self.realm.add(RealmSyncer.action(.delete, view, C.type))
          }
        }
      default:
        break
      }
    }
  }

}
