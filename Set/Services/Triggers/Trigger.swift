internal protocol Trigger {
  var trigger: (TickType, @escaping () -> Void) -> Void { get }
  init(trigger: @escaping (TickType, @escaping () -> Void) -> Void)
}
