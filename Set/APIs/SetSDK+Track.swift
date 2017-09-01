import Foundation

public extension SetSDK {
  public static func track(event: String, date: Date = now) {
    guard event != "app-active" else { return }
    SetSDK.instance.customEventsSketch.add(event: event, date: date)
  }
}
