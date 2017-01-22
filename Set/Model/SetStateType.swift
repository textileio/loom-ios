import RealmSwift

class SetState: Object {
  /// -1 == unknown, 0 == at known state, 1 == between known state
  dynamic var type: Int = -1
  dynamic var id: String = ""
  dynamic var start: Date = Date()
  dynamic var end: Date = Date()
  
  // swiftlint:disable function_parameter_count
//  convenience public init(lastState: String, lastStateStart: Date, lastStateEnd: Date, currentStateType: Int) {
//    self.init()
//    self.lastState = lastState
//    self.lastStateStart = lastStateStart
//    self.lastStateEnd = lastStateEnd
//    self.currentStateType = currentStateType
//  }
}
