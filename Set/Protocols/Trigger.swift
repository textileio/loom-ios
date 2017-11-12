internal protocol Trigger {
  var trigger: (TickType, () -> Void) -> Void { get set }
  init(trigger: (TickType, () -> Void) -> Void)
}
