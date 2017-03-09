import Foundation
import RxSwift
import CoreLocation
import Sketches
import RealmSwift
import RxRealm

struct TransitionLogsInput {
  let outState: SetTransitionState
  let inState: SetTransitionState
  init(outState: SetTransitionState, inState: SetTransitionState) {
    self.outState = outState
    self.inState = inState
  }
}

class TransitionLogs: Sketch {

  var id: String
  var logs: [TransitionLog]

  /// For Hashable
  public var hashValue: Int {
    return id.hashValue
  }

//  lazy private(set) var placesObserver: AnyObserver<SketchUpdate<Place>> = AnyObserver { event in
//    if case .next(let placesSketchUpdate) = event {
//      for merge in placesSketchUpdate.merged {
//        self.merge(stateA: merge.0.id, with: merge.1.id)
//      }
//    }
//  }
//
//  lazy private(set) var checkinObserver: AnyObserver<(SetTransitionState, SetTransitionState)> = AnyObserver { event in
//    if case .next(let stateChangeUpdate) = event {
//      if let _ = stateChangeUpdate.0.id, let _ = stateChangeUpdate.1.id {
//        let input = TransitionLogsInput(outState: stateChangeUpdate.0, inState: stateChangeUpdate.1)
//        self.add(input)
//      }
//    }
//  }

  init(logs: [TransitionLog] = []) {
    self.id = UUID().uuidString
    self.logs = logs
  }

  public func add(_ input: TransitionLogsInput) -> SketchUpdate<TransitionLog> {
    var update = SketchUpdate<TransitionLog>()

    let outState = input.outState
    let inState = input.inState
    let leftId = outState.id ?? ""
    let rightId = inState.id ?? ""
    var predictedId: String?
    var predictedStart: Date?

    if let prediction = SetSDK.instance.nextFromMarkov(leftId: leftId,
                                                       duration: outState.duration,
                                                       time: outState.end,
                                                       knownEndTime: true) {
      if prediction.count > 0 {
        predictedId = prediction[0].rightId
        predictedStart = prediction[0].leftEnd + prediction[0].transitionDuration
      }
    } else if let prediction = SetSDK.instance.allNextFromUnknown(leftId: leftId,
                                                                  time: outState.end,
                                                                  knownEndTime: true), prediction.count > 0 {
      predictedId = prediction[0].rightId
      predictedStart = prediction[0].arrival.date
    }

    let log = TransitionLog(leftId: leftId,
                            leftStart: outState.start,
                            leftEnd: outState.end,
                            leftDuration: Int(outState.duration),
                            rightId: rightId,
                            rightStart: inState.start,
                            predictedId: predictedId,
                            predictedStart: predictedStart)
    logs.append(log)
    update.added.insert(log)
    return update.distinct()
  }

  public func merge(stateA: String, with stateB: String) -> SketchUpdate<TransitionLog> {
    var update = SketchUpdate<TransitionLog>()
    var removals = [Int]()

    for (i, log) in logs.enumerated() {

      if log.leftId == stateB {
        log.leftId = stateA
        update.changed.insert(log)
      }

      if log.rightId == stateB {
        log.rightId = stateA
        update.changed.insert(log)
      }

      if log.predictedId == stateB {
        log.predictedId = stateA
        update.changed.insert(log)
      }

      if log.leftId == log.rightId {
        if i - 1 >= 0 &&
          logs[i - 1].leftId == log.leftId &&
          log.leftStart.timeIntervalSince(logs[i - 1].leftEnd) < 900 {

          log.leftStart = logs[i - 1].leftStart
          log.leftDuration = Int(log.leftEnd.timeIntervalSince(log.leftStart))
          update.changed.insert(log)

          if removals.count == 0 || removals[removals.count - 1] < i - 1 {
            removals.append(i - 1)
            update.removed.insert(logs[i - 1])
          }

        }
        if i + 1 <  logs.count &&
          logs[i + 1].leftId == log.leftId &&
          logs[i + 1].leftStart.timeIntervalSince(log.leftEnd) < 900 {

          logs[i + 1].leftStart = log.leftStart
          logs[i + 1].leftDuration = Int(logs[i + 1].leftEnd.timeIntervalSince(logs[i + 1].leftStart))
          update.changed.insert(logs[i + 1])

          if removals.count == 0 || removals[removals.count - 1] < i {
            removals.append(i)
            update.removed.insert(logs[i - 1])
          }

        }
      }
    }

    for removal in removals {
      logs.remove(at: removal)
    }

    return update.distinct()
  }

  public func clear() -> SketchUpdate<TransitionLog> {
    var update = SketchUpdate<TransitionLog>()

    logs.forEach { update.removed.insert($0) }
    logs.removeAll()

    return update.distinct()
  }

  public func printAll() {
    print("state_id, known_state, start, end, duration, target_id, target_start, known_target, predicted_target, predicted_start")

    var i = 0
    while i < logs.count {
      var left = logs[i].leftId
      left = left[left.startIndex..<left.index(left.startIndex, offsetBy: 8)]

      var right = logs[i].rightId
      right = right[right.startIndex..<right.index(right.startIndex, offsetBy: 8)]

      var predicted: String? = nil
      if let p = logs[i].predictedId {
        predicted = p[p.startIndex..<p.index(p.startIndex, offsetBy: 8)]
      }
      var predictedStart: Date? = nil
      if let ps = logs[i].predictedStart {
        predictedStart = ps
      }

      var knownState = false
      let countFromLeft = SetSDK.instance.transitionsSketch.visitationCountFrom(leftId: logs[i].leftId)
      if countFromLeft > 0 {
        knownState = true
      }

      var knownTarget = false
      let countFromRight = SetSDK.instance.transitionsSketch.visitationCountFrom(leftId: logs[i].rightId)
      if countFromRight > 0 {
        knownTarget = true
      }

      print("\(left), \(knownState), \(logs[i].leftStart), \(logs[i].leftEnd), \(logs[i].leftDuration), \(right), \(logs[i].rightStart), \(knownTarget), \(predicted), \(predictedStart)")

      i += 1
    }
  }

}

// MARK: Hashable

/// Hashable: Equal operator
func == (lhs: TransitionLogs, rhs: TransitionLogs) -> Bool {
  return lhs.id == rhs.id
}

/// Hashable: Not-equal operator
func != (lhs: TransitionLogs, rhs: TransitionLogs) -> Bool {
  return !(lhs.id == rhs.id)
}
