import Foundation
import RxSwift
import CoreLocation
import Sketches

class PlaceLogger {
  var statelog:  Array<(String, Int, Int, Int, String, Int, String, String)>
  weak var parent: SetSDK! = nil
  
  init() {
    self.statelog =  [(String, Int, Int, Int, String, Int, String, String)]()
  }

  public func update(outS: SetTransitionState, inS: SetTransitionState) {
    let left = outS.id ?? ""
    let right = inS.id ?? ""

    let duration = outS.end.timeIntervalSince(outS.start)
    let prediction = parent.nextFromMarkov(leftId: left, duration: duration, time: outS.end, knownEndTime: true)
    var pid = ""
    var pst = ""
    if let p = prediction {
      if p.count > 0 {
        pid = p[0].rightId
        pst = String(Int((p[0].leftEnd + p[0].transitionDuration).timeIntervalSince1970))
      }
    } else {
      let unknown = parent.allNextFromUnknown(leftId: left, time: outS.end, knownEndTime: true)
      if let p = unknown, p.count > 0 {
        pid = p[0].rightId
        pst = String(Int(p[0].arrival.date.timeIntervalSince1970))
      }
    }
    
    self.statelog.append((
      left,
      Int(outS.start.timeIntervalSince1970),
      Int(outS.end.timeIntervalSince1970),
      Int(outS.duration),
      right,
      Int(inS.start.timeIntervalSince1970),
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
        && self.statelog[i].1 - self.statelog[i - 1].2 < 900 {
          self.statelog[i].1 = self.statelog[i - 1].1
          self.statelog[i].3 = self.statelog[i].2 - self.statelog[i].1
          if removes.count == 0 || removes[removes.count - 1] < i - 1 {
            removes.append(i - 1)
          }
        }
        if i + 1 <  self.statelog.count
        && self.statelog[i + 1].0 == self.statelog[i].0
        && self.statelog[i + 1].1 - self.statelog[i].2 < 900 {
          self.statelog[i + 1].1 = self.statelog[i].1
          self.statelog[i + 1].3 = self.statelog[i + 1].2 - self.statelog[i + 1].1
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

  public func printLog() {
    print("state_id, known_state, start, end, duration, target_id, target_start, known_target, predicted_target, predicted_start")
    var i = 0
    while i < statelog.count {
      var left = statelog[i].0
      left = left[left.startIndex..<left.index(left.startIndex, offsetBy: 8)]

      var right = statelog[i].4
      right = right[right.startIndex..<right.index(right.startIndex, offsetBy: 8)]

      var predicted = statelog[i].6
      if predicted != "" {
        predicted = predicted[predicted.startIndex..<predicted.index(predicted.startIndex, offsetBy: 8)]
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
        self.update(outS: stateChangeUpdate.0, inS: stateChangeUpdate.1)
      }
    }
  }
}

