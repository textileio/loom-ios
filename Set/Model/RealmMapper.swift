import Foundation
import RealmSwift
import RxSwift
import RxRealm
import Sketches

protocol Persistable {
  associatedtype PersistableType: Object
  var persistableRepresentation: PersistableType { get }
}

extension SetPoint: Persistable {
  var persistableRepresentation: RealmPoint {
    let point = RealmPoint()
    point.accuracy = location.horizontalAccuracy
    point.datetime = location.timestamp
    point.latitude = location.coordinate.latitude
    point.longitude = location.coordinate.longitude
    point.motionType = activityType.rawValue
    point.speed = location.speed
    point.timestamp = location.timestamp.iso8601
    return point
  }
}

extension Place: Persistable {
  var persistableRepresentation: RealmPlace {
    let model = RealmPlace()
    model.id = id
    model.count = count
    model.mass = mass
    model.medianX = median[0]
    model.medianY = median[1]
    model.rawMedianX = rawMedian[0]
    model.rawMedianY = rawMedian[1]
    model.neighborId = neighborId ?? ""
    model.distToNeighbor = distToNeighbor
    model.lastUpdate = lastUpdate
    model.predictedParent = predictedParent
    return model
  }
}

extension Transition: Persistable {
  var persistableRepresentation: RealmTransition {
    let model = RealmTransition()
    model.id = id
    model.leftId = leftId
    model.rightId = rightId
    model.count = count
    model.parentId = parentId
    return model
  }
}

extension Histogram: Persistable {
  var persistableRepresentation: RealmHistogram {
    let model = RealmHistogram()
    model.id = id
    model.kmax = kmax
    model.domainMin = domainMin
    model.domainMax = domainMax
    model.isWeighted = isWeighted
    model.isGrowable = isGrowable
    return model
  }
}

extension Bin: Persistable {
  var persistableRepresentation: RealmBin {
    let model = RealmBin()
    model.id = id
    model.center = center
    model.count = count
    model.bucketId = bucketId
    model.parentId = parentId
    return model
  }
}

extension SetState: Persistable {
  var persistableRepresentation: RealmSetState {
    let model = RealmSetState()
    model.id = id
    model.type = type
    model.start = start
    model.end = end
    return model
  }
}

struct RealmMapper {
  var realm: Realm

  init(realm: Realm) {
    self.realm = realm
  }

  static func from(_ view: Place) -> RealmPlace {
    let model = RealmPlace()
    model.id = view.id
    model.count = view.count
    model.mass = view.mass
    model.medianX = view.median[0]
    model.medianY = view.median[1]
    model.rawMedianX = view.rawMedian[0]
    model.rawMedianY = view.rawMedian[1]
    model.neighborId = view.neighborId ?? ""
    model.distToNeighbor = view.distToNeighbor
    model.lastUpdate = view.lastUpdate
    model.predictedParent = view.predictedParent
    return model
  }

  static func to(_ model: RealmPlace) -> Place {
    let view = Place(center: [model.medianX, model.medianY],
                     date: model.lastUpdate,
                     id: model.id)
    view.count = model.count
    view.mass = model.mass
    view.median = [model.medianX, model.medianY]
    view.rawMedian = [model.rawMedianX, model.rawMedianY]
    view.neighborId = model.neighborId == "" ? nil : model.neighborId
    view.distToNeighbor = model.distToNeighbor
    view.lastUpdate = model.lastUpdate
    view.predictedParent = model.predictedParent
    return view
  }

  static func from(_ view: Bin) -> RealmBin {
    let model = RealmBin()
    model.id = view.id
    model.center = view.center
    model.count = view.count
    model.bucketId = view.bucketId
    model.parentId = view.parentId
    return model
  }

  static func to(_ model: RealmBin) -> Bin {
    let view = Bin(center: model.center,
                   count: model.count,
                   parentId: model.parentId,
                   id: model.id)
    return view
  }

  static func from(_ view: Histogram) -> RealmHistogram {
    let model = RealmHistogram()
    model.id = view.id
    model.kmax = view.kmax
    model.domainMin = view.domainMin
    model.domainMax = view.domainMax
    model.isWeighted = view.isWeighted
    model.isGrowable = view.isGrowable
    return model
  }

  static func to(_ model: RealmHistogram, bins: [RealmBin]) -> Histogram {
    let view = Histogram(id: model.id,
                         kmax: model.kmax,
                         isWeighted: model.isWeighted,
                         isGrowable: model.isGrowable,
                         bins: bins.map { to($0) })
    return view
  }

  static func from(_ view: Transition) -> RealmTransition {
    let model = RealmTransition()
    model.id = view.id
    model.leftId = view.leftId
    model.rightId = view.rightId
    model.count = view.count
    model.parentId = view.parentId
    return model
  }

  static func to(_ model: RealmTransition) -> Transition {
    let view = Transition(leftId: model.leftId,
                          rightId: model.rightId,
                          parentId: model.parentId,
                          id: model.id)
    return view
  }

  static func from(_ view: SetState) -> RealmSetState {
    let model = RealmSetState()
    model.id = view.id
    model.type = view.type
    model.start = view.start
    model.end = view.end
    return model
  }

  static func to(_ model: RealmSetState) -> SetState {
    let view = SetState(type: model.type,
                        id: model.id,
                        start: model.start,
                        end: model.end)
    return view
  }
  
  func writer<C>() -> AnyObserver<C> where C: Persistable {
    return AnyObserver<C> { event in
      switch event {
      case .next(let value):
        try! self.realm.write {
          self.realm.add(value.persistableRepresentation)
        }
      default:
        break
      }
    }
  }
  
  func writer<C>() -> AnyObserver<SketchUpdate<C>> where C: Persistable {
    return AnyObserver<SketchUpdate<C>> { event in
      switch event {
      case .next(let update):
        try! self.realm.write {
          update.added.forEach { view in
            self.realm.add(view.persistableRepresentation)
          }
          update.changed.forEach { view in
            self.realm.add(view.persistableRepresentation, update: true)
          }
          update.removed.forEach { view in
            self.realm.delete(view.persistableRepresentation)
          }
        }
      default:
        break
      }
    }
  }
  
  func writer<C, D>() -> AnyObserver<(SketchUpdate<C>, SketchUpdate<D>)> where C: Persistable, D: Persistable {
    return AnyObserver<(SketchUpdate<C>, SketchUpdate<D>)> { event in
      switch event {
      case .next(let update):
        try! self.realm.write {
          update.0.added.forEach { view in
            self.realm.add(view.persistableRepresentation)
          }
          update.1.added.forEach { view in
            self.realm.add(view.persistableRepresentation)
          }
          update.0.changed.forEach { view in
            self.realm.add(view.persistableRepresentation, update: true)
          }
          update.1.changed.forEach { view in
            self.realm.add(view.persistableRepresentation, update: true)
          }
          update.0.removed.forEach { view in
            self.realm.delete(view.persistableRepresentation)
          }
          update.1.removed.forEach { view in
            self.realm.delete(view.persistableRepresentation)
          }
        }
      default:
        break
      }
    }
  }

  func write<C>(_ update: SketchUpdate<C>, from: (_ view: C) -> Object) where C: Sketchable {
    try! realm.write {
      update.added.forEach { view in
        realm.add(from(view))
      }
      update.changed.forEach { view in
        realm.add(from(view), update: true)
      }
      update.removed.forEach { view in
        realm.delete(from(view))
      }
    }
  }

  func write(_ view: SetState) {
    try! realm.write {
      realm.add(RealmMapper.from(view), update: true)
    }
  }
  
}
