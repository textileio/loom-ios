import RxSwift
import CoreLocation
import Sketches
import RealmSwift
import RxRealm


/// An object representing a change to a sketch
//public struct SketchUpdate<T where T : Sketchable> {
//
//  /// Added centroid
//  public var added: Set<T>
//
//  /// Changed centroids
//  public var changed: Set<T>
//
//  /// Removed centroids
//  public var removed: Set<T>
//
//  /// Merged centroids (0: kept, 1: removed)
//  public var merged: [(T, T)]
//
//  /**
//   Initializes a new update.
//
//   - Returns: An empty update.
//   */
//  public init()
//
//  /**
//   Removes duplicates from the update.
//
//   - Returns: The update.
//   */
//  public mutating func distinct() -> Sketches.SketchUpdate<T>
//
//  public static func merge(_ updates: [Sketches.SketchUpdate<T>]) -> Sketches.SketchUpdate<T>
//}


class StateLogger {
  var statelog:  Array<(String, Date, Date, Int, String, Date, String?, Date?)>
  weak var parent: SetSDK! = nil
  
  init(states: [(String, Date, Date, Int, String, Date, String?, Date?)]? = nil) {
    self.statelog =  [(String, Date, Date, Int, String, Date, String?, Date?)]()
    if let s = states {
      self.statelog = s
    }
  }

  public func add(outS: SetTransitionState, inS: SetTransitionState) {
    let left = outS.id ?? ""
    let right = inS.id ?? ""

    let duration = outS.end.timeIntervalSince(outS.start)
    let prediction = parent.nextFromMarkov(leftId: left, duration: duration, time: outS.end, knownEndTime: true)
    var pid: String? = nil
    var pst: Date? = nil
    if let p = prediction {
      if p.count > 0 {
        pid = p[0].rightId
        pst = p[0].leftEnd + p[0].transitionDuration
      }
    } else {
      let unknown = parent.allNextFromUnknown(leftId: left, time: outS.end, knownEndTime: true)
      if let p = unknown, p.count > 0 {
        pid = p[0].rightId
        pst = p[0].arrival.date
      }
    }
    
    self.statelog.append((
      left,
      outS.start,
      outS.end,
      Int(outS.duration),
      right,
      inS.start,
      pid,
      pst
    ))
  }

  public func merge(stateA: String, with stateB: String) {
    var i = 0
    var removes = [Int]()
    while i < self.statelog.count {
      if self.statelog[i].0 == stateB {
        self.statelog[i].0 = stateA
      }
      if self.statelog[i].4 == stateB {
        self.statelog[i].4 = stateA
      }
      if self.statelog[i].6 == stateB {
        self.statelog[i].6 = stateA
      }
      if self.statelog[i].0 == self.statelog[i].4 {
        if i - 1 >= 0
        && self.statelog[i - 1].0 == self.statelog[i].0
        && self.statelog[i].1.timeIntervalSince(self.statelog[i - 1].2) < 900 {
          self.statelog[i].1 = self.statelog[i - 1].1
          self.statelog[i].3 = Int(self.statelog[i].2.timeIntervalSince(self.statelog[i].1))
          if removes.count == 0 || removes[removes.count - 1] < i - 1 {
            removes.append(i - 1)
          }
        }
        if i + 1 <  self.statelog.count
        && self.statelog[i + 1].0 == self.statelog[i].0
        && self.statelog[i + 1].1.timeIntervalSince(self.statelog[i].2) < 900 {
          self.statelog[i + 1].1 = self.statelog[i].1
          self.statelog[i + 1].3 = Int(self.statelog[i + 1].2.timeIntervalSince(self.statelog[i + 1].1))
          if removes.count == 0 || removes[removes.count - 1] < i {
            removes.append(i)
          }
        }
      }
      i += 1
    }
    while removes.count > 0 {
      if let i = removes.popLast() {
        statelog.remove(at: i)
      }
    }
  }


  public func clear() {
    statelog = [(String, Date, Date, Int, String, Date, String?, Date?)]()
  }


  public func dump() -> [(String, Bool, Date, Date, Int, String, Date, Bool, String?, Date?)] {
    // Output tuple:
    // state_id, known_state, start, end, duration, target_id, target_start, known_target, predicted_target, predicted_start
    var result  = [(String, Bool, Date, Date, Int, String, Date, Bool, String?, Date?)]()
    var i = 0
    while i < statelog.count {
      let knownState = self.parent.transitionsSketch.visitationCountFrom(leftId: statelog[i].0)
      let knownTarget = self.parent.transitionsSketch.visitationCountFrom(leftId: statelog[i].4)
      let row = (
        statelog[i].0,
        knownState > 0,
        statelog[i].1,
        statelog[i].2,
        statelog[i].3,
        statelog[i].4,
        statelog[i].5,
        knownTarget > 0,
        statelog[i].6,
        statelog[i].7
      )
      result.append(row)
      i += 1
    }
    return result
  }

  public func printLog() {
    print("state_id, known_state, start, end, duration, target_id, target_start, known_target, predicted_target, predicted_start")
    var i = 0
    while i < statelog.count {
      var left = statelog[i].0
      left = left[left.startIndex..<left.index(left.startIndex, offsetBy: 8)]

      var right = statelog[i].4
      right = right[right.startIndex..<right.index(right.startIndex, offsetBy: 8)]

      var predicted = statelog[i].6
      if let p = predicted {
        predicted = p[p.startIndex..<p.index(p.startIndex, offsetBy: 8)]
      }

      var known_state = false
      if i > 0 {
        if statelog[0...(i-1)].map({ $0.0 }).contains(statelog[i].0) {
          known_state = true
        }
      }

      var known_target = false
      if i > 0 {
        if statelog[0...(i-1)].map({ $0.0 }).contains(statelog[i].4) {
          known_target = true
        }
      }
      print("\(left), \(known_state), \(statelog[i].1), \(statelog[i].2), \(statelog[i].3), \(right), \(statelog[i].5), \(known_target), \(predicted), \(statelog[i].7)")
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
        self.add(outS: stateChangeUpdate.0, inS: stateChangeUpdate.1)
      }
    }
  }
}


class LogPersistor {

  let rawLocationData: Observable<(CLLocation, SetActivityType)>
  let realm: Realm
  let disposeBag = DisposeBag()

  func setup() {
    rawLocationData
      .map { location, activityType -> RealmPoint in
        let point = RealmPoint()
        point.datetime = location.timestamp
        point.latitude = location.coordinate.latitude
        point.longitude = location.coordinate.longitude
        point.activityType = activityType.rawValue
        point.timestamp = location.timestamp.iso8601
        return point
      }
      .subscribe(realm.rx.add())
      .addDisposableTo(disposeBag)
  }

  init(rawLocationData: Observable<(CLLocation, SetActivityType)>, realm: Realm) {
    self.rawLocationData = rawLocationData
    self.realm = realm
    setup()
  }
}

