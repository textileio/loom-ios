import Foundation

public extension Loom {

  public static func track(event: String, date: Date? = nil) {
    guard !Loom.internalEvents.contains(event),
          Loom.instance.state == .running else {
      return
    }
    Loom.instance.trigger(tickType: .customEvent(name: event, date: date ?? now))
  }
}
