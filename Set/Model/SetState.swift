class SetState {
  /// -1 == unknown, 0 == at known state, 1 == between known state
  var type: Int
  var id: String
  var start: Date
  var end: Date
  
  init(type: Int, id: String, start: Date, end: Date) {
    self.type = type
    self.id = id
    self.start = start
    self.end = end
  }
}
