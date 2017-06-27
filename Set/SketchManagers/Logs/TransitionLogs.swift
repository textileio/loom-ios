import Foundation
import RxSwift

struct TransitionLogsInput {
  let left: SetTransitionState
  let right: SetTransitionState
  init(left: SetTransitionState, right: SetTransitionState) {
    self.left = left
    self.right = right
  }
}

class TransitionLogs: Sketch {

  var id: String
  var logs: [TransitionLog]

  var count: Int {
    return logs.count
  }

  /// For Hashable
  var hashValue: Int {
    return id.hashValue
  }

  init(logs: [TransitionLog] = []) {
    self.id = UUID().uuidString
    self.logs = logs
  }

  func add(_ input: TransitionLogsInput) -> SketchUpdate<TransitionLog> {
    var update = SketchUpdate<TransitionLog>()

    guard
      let leftId = input.left.id,
      let rightId = input.right.id
      else { return update }

    var predictedId: String?
    var predictedStart: Date?

    let prediction = SetSDK.instance.nextFromMarkov(leftId: leftId,
                                                       duration: input.left.duration,
                                                       time: input.left.end,
                                                       knownEndTime: true)
      if prediction.count > 0 {
        predictedId = prediction[0].rightId
        predictedStart = prediction[0].arrival.date
      }

    let log = TransitionLog(leftId: leftId,
                            leftStart: input.left.start,
                            leftEnd: input.left.end,
                            leftDuration: Int(input.left.duration),
                            rightId: rightId,
                            rightStart: input.right.start,
                            predictedId: predictedId,
                            predictedStart: predictedStart)
    logs.append(log)
    update.added.insert(log)

    return update.distinct()
  }

  func merge(_ stateA: String, with stateB: String) -> SketchUpdate<TransitionLog> {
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

          if !removals.contains(i - 1) {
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

          if !removals.contains(i) {
            removals.append(i)
            update.removed.insert(logs[i])
          }
        }
      }
    }

    for removal in removals.reversed() {
      logs.remove(at: removal)
    }

    return update.distinct()
  }

  func remove(_ state: String) -> SketchUpdate<TransitionLog> {
    var update = SketchUpdate<TransitionLog>()
    logs.enumerated()
      .filter { _, log -> Bool in
        return log.leftId == state || log.rightId == state || log.predictedId == state
      }
      .map { $0.offset }
      .reversed()
      .forEach { index in
        update.removed.insert(logs.remove(at: index))
      }
    return update
  }

  func merge(_ stateA: String, with stateB: String) -> Observable<SketchUpdate<TransitionLog>> {
    return Observable.just(merge(stateA, with: stateB))
  }

  func clear() -> SketchUpdate<TransitionLog> {
    var update = SketchUpdate<TransitionLog>()

    logs.forEach { update.removed.insert($0) }
    logs.removeAll()

    return update.distinct()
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
