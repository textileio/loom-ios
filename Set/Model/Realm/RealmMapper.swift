import Foundation
import CoreLocation
import RealmSwift
import CoreMotion

internal protocol Persistable {
  associatedtype PersistableType: Object
  var persistableRepresentation: PersistableType { get }
  init(persisted: PersistableType)
  func delete(persisted: PersistableType)
}

internal final class RealmMapper {
  let realm: Realm
  let persistant: Bool

  init(realm: Realm, persistant: Bool) {
    self.realm = realm
    self.persistant = persistant
  }

  func write<C>(_ persistable: C) where C: Persistable {
    guard persistant else { return }
    try! realm.write {
      realm.add(persistable.persistableRepresentation, update: true)
    }
  }

  func write<C>(_ persistables: [C]) where C: Persistable {
    guard persistant else { return }
    try! realm.write {
      for persistable in persistables {
        realm.add(persistable.persistableRepresentation, update: true)
      }
    }
  }

  func write<C>(_ update: SketchUpdate<C>) where C: Persistable {
    guard persistant else { return }
    try! realm.write {
      update.added.forEach { view in
        realm.add(view.persistableRepresentation, update: true)
      }
      update.changed.forEach { view in
        realm.add(view.persistableRepresentation, update: true)
      }
      update.removed.forEach { view in
        let predicate = NSPredicate(format: "\(view.primaryIdName) = %@", view.primaryId)
        realm.objects(C.PersistableType.self).filter(predicate).forEach {
          view.delete(persisted: $0)
        }
      }
    }
  }

}

// Used to avoid the "Realm already in a write transaction" Exception
// e.g., a SyncAction is created, the change notification fires off
// before (!) the write transaction completes, and as a result we delete
// it. Only seen during a test where the stubbed sync request return immediately.
// https://github.com/realm/realm-cocoa/issues/4511#issuecomment-270962198
extension Realm {
  func safeWrite(_ block: (() throws -> Void)) throws {
    if isInWriteTransaction {
      try block()
    } else {
      try write(block)
    }
  }
}
