import Foundation
import RealmSwift
import Sketches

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

  func write<C>(_ update: SketchUpdate<C>, from: (_ view: C) -> Object) where C: Sketchable {
    if let added = update.added {
      try! realm.write {
        realm.add(from(added))
      }
    }
    update.changed.forEach { bin in
      try! realm.write {
        realm.add(from(bin), update: true)
      }
    }
    update.removed.forEach { remove in
      try! realm.write {
        realm.delete(from(remove))
      }
    }
  }

  func write(_ view: SetState) {
    try! realm.write {
      realm.add(RealmMapper.from(view), update: true)
    }
  }
  
}
