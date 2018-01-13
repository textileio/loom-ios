import Foundation

public extension SetSDK {

  public static func track(event: String, date: Date? = nil) {
    guard !SetSDK.internalEvents.contains(event),
          SetSDK.instance.state == .running else {
      return
    }
    SetSDK.instance.trigger(tickType: .customEvent(name: event, date: date ?? now))
  }
}
