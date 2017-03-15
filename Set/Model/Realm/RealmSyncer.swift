import Foundation
import RealmSwift
import RxSwift
import RxRealm
import Sketches
import SwiftyJSON

enum SyncActionType: String {
  case create = "create"
  case update = "update"
  case delete = "delete"
}

enum SyncableType: String {
  case transitionLog = "transitionLog"
}

protocol Syncable {
  var association: String { get }
  var type: SyncableType { get }
  func toString() -> String?
}

class SyncAction: Object {
  dynamic var id: String = UUID().uuidString
  dynamic var association: String = ""
  dynamic var type: String = ""
  dynamic var action: String = ""
  dynamic var data: String?

  override static func primaryKey() -> String? {
    return "id"
  }

  func toJSON() -> [String: Any] {
    var json: [String: Any] = [
      "association": association,
      "action": action
    ]
    if let data = data {
      json["data"] = data
    }
    return json
  }
}

extension TransitionLog: Syncable {

  var association: String { return self.id }
  var type: SyncableType { return .transitionLog }

  func toString() -> String? {
    var data: [String: Any] = [
      "id": id,
      "left_id": leftId,
      "left_start": leftStart.iso8601,
      "left_end": leftEnd.iso8601,
      "left_duration": leftDuration,
      "right_id": rightId,
      "right_start": rightStart.iso8601
    ]
    if let predictedId = predictedId {
      data["predicted_id"] = predictedId
    }
    if let predictedStart = predictedStart {
      data["predicted_start"] = predictedStart.iso8601
    }
    return JSON(data).rawString()
  }
}

struct RealmSyncer {
  var realm: Realm

  init(realm: Realm) {
    self.realm = realm
  }

  private static func getAction(_ actionType: SyncActionType, _ view: Syncable) -> SyncAction {
    let action = SyncAction()
    action.association = view.association
    action.type = view.type.rawValue
    action.action = actionType.rawValue
    switch actionType {
    case .create, .update:
      action.data = view.toString()
    default: break
    }
    return action
  }

  func writer<C>() -> AnyObserver<SketchUpdate<C>> where C: Syncable {
    return AnyObserver<SketchUpdate<C>> { event in
      switch event {
      case .next(let update):
        DispatchQueue.main.async {
          try! self.realm.write {
            update.added.forEach { view in
              self.realm.add(RealmSyncer.getAction(.create, view))
            }
            update.changed.forEach { view in
              self.realm.add(RealmSyncer.getAction(.update, view))
            }
            update.removed.forEach { view in
              self.realm.add(RealmSyncer.getAction(.delete, view))
            }
          }
        }
      default:
        break
      }
    }
  }

}
