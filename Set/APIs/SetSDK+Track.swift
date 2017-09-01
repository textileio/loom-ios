import Foundation

public extension SetSDK {

  public static func track(event: String, date: Date = now) {
    guard !SetSDK.internalEvents.contains(event) else { return }
    SetSDK.instance.customEventsSketch.add(event: event, date: date)
  }

}
