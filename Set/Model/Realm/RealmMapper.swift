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

extension Feature: Persistable {

  internal init(persisted: RealmFeature) {
    var header: [String]?
    if let parsedHeader = try? JSONSerialization.jsonObject(with: persisted.header, options: []) {
      header = parsedHeader as? [String]
    }
    var vector: [Double]?
    if let parsedVector = try? JSONSerialization.jsonObject(with: persisted.vector, options: []) {
      vector = parsedVector as? [Double]
    }
    self.init(id: persisted.id,
              name: persisted.name,
              created: persisted.created,
              header: header ?? [],
              vector: vector ?? [],
              version: persisted.version,
              association: persisted.association)
  }

  internal var persistableRepresentation: RealmFeature {
    let headerData: Data? = try? JSONSerialization.data(withJSONObject: header, options: [])
    let vectorData: Data? = try? JSONSerialization.data(withJSONObject: vector, options: [])
    let model = RealmFeature()
    model.id = id
    model.name = name
    model.created = created
    model.header = headerData ?? Data()
    model.vector = vectorData ?? Data()
    model.version = version
    model.association = association
    return model
  }

  internal func delete(persisted: RealmFeature) {
    persisted.realm?.delete(persisted)
  }
}

extension FeatureCollection: Persistable {

  internal init(persisted: RealmFeatureCollection) {
    self.init(id: persisted.id,
              features: persisted.features.map { Feature(persisted: $0) },
              created: persisted.created)
  }

  internal var persistableRepresentation: RealmFeatureCollection {
    let model = RealmFeatureCollection()
    model.features += features.map { $0.persistableRepresentation }
    model.created = created
    model.id = id
    return model
  }

  internal func delete(persisted: RealmFeatureCollection) {
    persisted.features.forEach { feature in
      feature.realm?.delete(feature)
    }
    persisted.realm?.delete(persisted)
  }
}

extension InterpreterLog: Persistable {

  internal init(persisted: RealmInterpreterLog) {
    var validationData: [Double]?
    if let persistedValidationData = persisted.validationData,
       let parsedValidationData = try? JSONSerialization.jsonObject(with: persistedValidationData, options: []) {
      validationData = parsedValidationData as? [Double]
    }
    self.init(id: persisted.id,
              name: persisted.name,
              created: persisted.created,
              input: FeatureCollection(persisted: persisted.input!),
              output: persisted.output != nil ? Feature(persisted: persisted.output!): nil,
              validationData: validationData,
              validated: persisted.validated,
              correction: persisted.correction != nil ? Feature(persisted: persisted.correction!): nil)
  }

  internal var persistableRepresentation: RealmInterpreterLog {
    var validationDataData: Data?
    if let validationData = validationData {
      validationDataData = try? JSONSerialization.data(withJSONObject: validationData, options: [])
    }
    let model = RealmInterpreterLog()
    model.id = id
    model.name = name
    model.created = created
    model.input = input.persistableRepresentation
    model.output = output?.persistableRepresentation
    model.validationData = validationDataData
    model.validated = validated
    model.correction = correction?.persistableRepresentation
    return model
  }

  internal func delete(persisted: RealmInterpreterLog) {
    if let input = persisted.input {
      input.features.forEach { feature in
        feature.realm?.delete(feature)
      }
      input.realm?.delete(input)
    }
    if let output = persisted.output {
      output.realm?.delete(output)
    }
    if let correction = persisted.correction {
      correction.realm?.delete(correction)
    }
    persisted.realm?.delete(persisted)
  }
}

extension LayerData: Persistable {

  internal init(persisted: RealmLayerData) {
    var weights: [[Double]]?
    if let persistedWeights = persisted.weights,
       let parsedWeights = try? JSONSerialization.jsonObject(with: persistedWeights, options: []) {
      weights = parsedWeights as? [[Double]]
    }
    self.init(name: persisted.name,
              id: persisted.id,
              weights: weights,
              order: persisted.order,
              version: persisted.version)
  }

  internal var persistableRepresentation: RealmLayerData {
    var weightsData: Data?
    if let weights = weights {
      weightsData = try? JSONSerialization.data(withJSONObject: weights, options: [])
    }
    let model = RealmLayerData()
    model.id = id
    model.name = name
    model.weights = weightsData
    model.order = order
    model.version = version
    return model
  }

  internal func delete(persisted: RealmLayerData) {
    persisted.realm?.delete(persisted)
  }
}

extension OptimizerData: Persistable {

  internal init(persisted: RealmOptimizerData) {
    var cache: [[[[Double]]]]?
    if let parsedCache = try? JSONSerialization.jsonObject(with: persisted.cache, options: []) {
      cache = parsedCache as? [[[[Double]]]]
    }
    self.init(name: persisted.name,
              iterations: persisted.iterations,
              cache: cache ?? [],
              version: persisted.version)
  }

  internal var persistableRepresentation: RealmOptimizerData {
    let cacheData: Data? = try? JSONSerialization.data(withJSONObject: cache, options: [])
    let model = RealmOptimizerData()
    model.name = name
    model.iterations = iterations
    model.cache = cacheData ?? Data()
    model.version = version
    return model
  }

  internal func delete(persisted: RealmOptimizerData) {
    persisted.realm?.delete(persisted)
  }
}

extension ActivityRecord: Persistable {

  internal init(persisted: RealmActivityRecord) {
    self.init(
      stationary: persisted.stationary,
      walking: persisted.walking,
      running: persisted.running,
      automotive: persisted.automotive,
      cycling: persisted.cycling,
      unknown: persisted.unknown,
      timestamp: persisted.timestamp,
      confidence: CMMotionActivityConfidence(rawValue: persisted.confidence)!)
  }

  internal var persistableRepresentation: RealmActivityRecord {
    let model = RealmActivityRecord()
    model.stationary = stationary
    model.walking = walking
    model.running = running
    model.automotive = automotive
    model.cycling = cycling
    model.unknown = unknown
    model.timestamp = timestamp
    model.confidence = confidence.rawValue
    return model
  }

  internal func delete(persisted: RealmActivityRecord) {
    persisted.realm?.delete(persisted)
  }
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
