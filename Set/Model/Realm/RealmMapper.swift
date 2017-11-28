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

extension Bounds: Persistable {

  internal init(persisted: RealmBounds) {
    switch persisted.type {
    case "unknown":
      self = .unknown
    case "past":
      self = .past(start: persisted.start ?? now, end: persisted.end ?? now)
    case "current":
      var endPrediction: DatePrediction?
      if let end = persisted.end {
        endPrediction = DatePrediction(end, window: persisted.endWindow, confidence: persisted.endConfidence)
      }
      self = .current(start: persisted.start ?? now, end: endPrediction)
    case "future":
      var startPrediction: DatePrediction?
      if let start = persisted.start {
        startPrediction = DatePrediction(start, window: persisted.startWindow, confidence: persisted.startConfidence)
      }
      var endPrediction: DatePrediction?
      if let end = persisted.end {
        endPrediction = DatePrediction(end, window: persisted.endWindow, confidence: persisted.endConfidence)
      }
      self = .future(start: startPrediction, end: endPrediction)
    default:
      self = .unknown
    }
  }

  internal var persistableRepresentation: RealmBounds {
    let model = RealmBounds()
    switch self {
    case .unknown:
      model.type = "unknown"
    case let .past(start, end):
      model.type = "past"
      model.start = start
      model.end = end
    case let .current(start, end):
      model.type = "current"
      model.start = start
      if let end = end {
        model.end = end.date
        model.endWindow = end.window
        model.endConfidence = end.confidence
      }
    case let .future(start, end):
      model.type = "future"
      if let start = start {
        model.start = start.date
        model.startWindow = start.window
        model.startConfidence = start.confidence
      }
      if let end = end {
        model.end = end.date
        model.endWindow = end.window
        model.endConfidence = end.confidence
      }
    }
    return model
  }

  internal func delete(persisted: RealmBounds) {
    persisted.realm?.delete(persisted)
  }
}

extension ContextEvent: Persistable {

  internal init(persisted: RealmContextEvent) {
    let bounds: Bounds = persisted.bounds.flatMap { Bounds(persisted: $0) } ?? .unknown
    let eventType: EventType
    switch persisted.type {
    case "start":
      eventType = .start(bounds: bounds)
    case "end":
      eventType = .end(bounds: bounds)
    default:
      eventType = .data(bounds: bounds)
    }
    var info: [String : [String : Any]] = [:]
    if let persistedInfo = try? JSONSerialization.jsonObject(with: persisted.info, options: []),
       let parsedInfo = persistedInfo as? [String : [String : Any]] {
      info = parsedInfo
    }
    self.init(id: persisted.id,
              type: eventType,
              handlerId: persisted.handlerId,
              created: persisted.created,
              info: info,
              sdkVersion: persisted.sdkVersion)
  }

  internal var persistableRepresentation: RealmContextEvent {
    let infoData: Data? = try? JSONSerialization.data(withJSONObject: info, options: [])
    let model = RealmContextEvent()
    model.id = id
    model.handlerId = handlerId
    model.created = created
    switch type {
    case .start(let bounds):
      model.type = "start"
      model.bounds = bounds.persistableRepresentation
    case .end(let bounds):
      model.type = "end"
      model.bounds = bounds.persistableRepresentation
    case .data(let bounds):
      model.type = "data"
      model.bounds = bounds.persistableRepresentation
    }
    model.bounds?.id = model.id
    model.info = infoData ?? Data()
    model.sdkVersion = sdkVersion
    return model
  }

  internal func delete(persisted: RealmContextEvent) {
    if let bounds = persisted.bounds {
      bounds.realm?.delete(bounds)
    }
    persisted.realm?.delete(persisted)
  }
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
