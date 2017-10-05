import Foundation

internal final class TransitionLog: Sketchable {
  var id: String
  var leftId: String
  var leftStart: Date
  var leftEnd: Date
  var leftDuration: Int
  var rightId: String
  var rightStart: Date
  var predictedId: String?
  var predictedStart: Date?

  /// For Hashable
  var hashValue: Int {
    return id.hashValue
  }

  init(id: String = UUID().uuidString, leftId: String, leftStart: Date, leftEnd: Date, leftDuration: Int, rightId: String, rightStart: Date, predictedId: String?, predictedStart: Date?) {
    self.id = id
    self.leftId = leftId
    self.leftStart = leftStart
    self.leftEnd = leftEnd
    self.leftDuration = leftDuration
    self.rightId = rightId
    self.rightStart = rightStart
    self.predictedId = predictedId
    self.predictedStart = predictedStart
  }
}

// MARK: Hashable
internal func == (lhs: TransitionLog, rhs: TransitionLog) -> Bool {
  return lhs.id == rhs.id }
internal func != (lhs: TransitionLog, rhs: TransitionLog) -> Bool {
  return !(lhs.id == rhs.id)
}
