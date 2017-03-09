import RxSwift
import CoreLocation
import Sketches
import RealmSwift
import RxRealm

class StateLogger {
  let realm: Realm
  var statelog:  Array<StateLoggerRow>
  weak var parent: SetSDK?
  
  init(realm: Realm, parent: SetSDK) {
    self.realm = realm
    self.statelog = self.realm.objects(StateLoggerRow.self).toArray().sorted(by: {$0.leftStart < $1.leftStart})
    self.parent = parent
  }

  public func add(_ input: StateLoggerInput) {
    let outS = input.outS
    let inS = input.inS

    let left = outS.id ?? ""
    let right = inS.id ?? ""
    
    let duration = outS.end.timeIntervalSince(outS.start)
    let prediction = parent?.nextFromMarkov(leftId: left, duration: duration, time: outS.end, knownEndTime: true)
    var pid: String? = nil
    var pst: Date? = nil
    if let p = prediction {
      if p.count > 0 {
        pid = p[0].rightId
        pst = p[0].leftEnd + p[0].transitionDuration
      }
    } else {
      let unknown = parent?.allNextFromUnknown(leftId: left, time: outS.end, knownEndTime: true)
      if let p = unknown, p.count > 0 {
        pid = p[0].rightId
        pst = p[0].arrival.date
      }
    }

    try! realm.write {
      let newRow = StateLoggerRow(
                    leftId: left,
                    leftStart: outS.start,
                    leftEnd: outS.end,
                    leftDuration: Int(outS.duration),
                    rightId: right,
                    rightStart: inS.start,
                    predictedId: pid,
                    predictedStart: pst)
      self.statelog.append(newRow)
      realm.add(newRow)
    }
  }

  public func merge(stateA: String, with stateB: String) {
    var i = 0
    var removes = [Int]()
    while i < self.statelog.count {
      if self.statelog[i].leftId == stateB {
        try! realm.write {
          self.statelog[i].leftId = stateA
        }
      }
      if self.statelog[i].rightId == stateB {
        try! realm.write {
          self.statelog[i].rightId = stateA
        }
      }
      if self.statelog[i].predictedId == stateB {
        try! realm.write {
          self.statelog[i].predictedId = stateA
        }
      }
      if self.statelog[i].leftId == self.statelog[i].rightId {
        if i - 1 >= 0
        && self.statelog[i - 1].leftId == self.statelog[i].leftId
          && self.statelog[i].leftStart.timeIntervalSince(self.statelog[i - 1].leftEnd) < 900 {
          try! realm.write {
            self.statelog[i].leftStart = self.statelog[i - 1].leftStart
            self.statelog[i].leftDuration = Int(self.statelog[i].leftEnd.timeIntervalSince(self.statelog[i].leftStart))
          }
          if removes.count == 0 || removes[removes.count - 1] < i - 1 {
            removes.append(i - 1)
          }
        }
        if i + 1 <  self.statelog.count
        && self.statelog[i + 1].leftId == self.statelog[i].leftId
          && self.statelog[i + 1].leftStart.timeIntervalSince(self.statelog[i].leftEnd) < 900 {
          try! realm.write {
            self.statelog[i + 1].leftStart = self.statelog[i].leftStart
            self.statelog[i + 1].leftDuration = Int(self.statelog[i + 1].leftEnd.timeIntervalSince(self.statelog[i + 1].leftStart))
          }
          if removes.count == 0 || removes[removes.count - 1] < i {
            removes.append(i)
          }
        }
      }
      i += 1
    }

    try! self.realm.write {
      while removes.count > 0 {
        if let i = removes.popLast() {
          let tmpObj = self.statelog[i]
          self.statelog.remove(at: i)
          self.realm.delete(tmpObj)
        }
      }
    }
  }

  public func clear() {
    try! realm.write {
      realm.delete(statelog)
    }
    statelog = Array<StateLoggerRow>()
  }

  public func dump() -> Array<StateLoggerRow> {
    return statelog
  }

  public func printLog() {
    print("state_id, known_state, start, end, duration, target_id, target_start, known_target, predicted_target, predicted_start")
    var i = 0
    while i < statelog.count {
      var left = statelog[i].leftId
      left = left[left.startIndex..<left.index(left.startIndex, offsetBy: 8)]

      var right = statelog[i].rightId
      right = right[right.startIndex..<right.index(right.startIndex, offsetBy: 8)]

      var predicted: String? = nil
      if let p = statelog[i].predictedId {
        predicted = p[p.startIndex..<p.index(p.startIndex, offsetBy: 8)]
      }
      var predictedStart: Date? = nil
      if let ps = statelog[i].predictedStart {
        predictedStart = ps
      }

      var knownState = false
      if let ks = self.parent?.transitionsSketch.visitationCountFrom(leftId: statelog[i].leftId), ks > 0 {
        knownState = true
      }
      var knownTarget = false
      if let kt = self.parent?.transitionsSketch.visitationCountFrom(leftId: statelog[i].rightId), kt > 0 {
        knownTarget = true
      }

      print("\(left), \(knownState), \(statelog[i].leftStart), \(statelog[i].leftEnd), \(statelog[i].leftDuration), \(right), \(statelog[i].rightStart), \(knownTarget), \(predicted), \(predictedStart)")
      i += 1
    }
  }
  
  lazy private(set) var placesObserver: AnyObserver<SketchUpdate<Place>> = AnyObserver { event in
    if case .next(let placesSketchUpdate) = event {
      for merge in placesSketchUpdate.merged {
        self.merge(stateA: merge.0.id, with: merge.1.id)
      }
    }
  }

  lazy private(set) var checkinObserver: AnyObserver<(SetTransitionState, SetTransitionState)> = AnyObserver { event in
    if case .next(let stateChangeUpdate) = event {
      if let _ = stateChangeUpdate.0.id, let _ = stateChangeUpdate.1.id {
        let stateInput = StateLoggerInput(outS: stateChangeUpdate.0, inS: stateChangeUpdate.1)
        self.add(stateInput)
      }
    }
  }
}

class StateLoggerInput {
  let outS: SetTransitionState
  let inS: SetTransitionState
  init(outS: SetTransitionState, inS: SetTransitionState) {
    self.outS = outS
    self.inS = inS
  }
}

public class StateLoggerRow: Object {
  dynamic public var id: String = UUID().uuidString
  dynamic var leftId: String = ""
  dynamic var leftStart: Date = Date()
  dynamic var leftEnd: Date = Date()
  dynamic var leftDuration: Int = 0
  dynamic var rightId: String = ""
  dynamic var rightStart: Date = Date()
  dynamic var predictedId: String? = nil
  dynamic var predictedStart: Date? = nil

  convenience public init(leftId: String, leftStart: Date, leftEnd: Date, leftDuration: Int, rightId: String, rightStart: Date, predictedId: String?, predictedStart: Date?) {
    self.init()
    self.leftId = leftId
    self.leftStart = leftStart
    self.leftEnd = leftEnd
    self.leftDuration = leftDuration
    self.rightId = rightId
    self.rightStart = rightStart
    self.predictedId = predictedId
    self.predictedStart = predictedStart
  }

  override public static func primaryKey() -> String? {
    return "id"
  }
}

//// MARK: Hashable
//func == (lhs: StateLoggerRow, rhs: StateLoggerRow) -> Bool {
//  return lhs.id == rhs.id }
//func != (lhs: StateLoggerRow, rhs: StateLoggerRow) -> Bool {
//  return !(lhs.id == rhs.id)
//}

