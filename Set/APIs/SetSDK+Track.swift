import Foundation

public extension SetSDK {

  public static func track(event: String, date: Date? = nil) {
    guard !SetSDK.internalEvents.contains(event),
          SetSDK.instance.running else {
      return
    }
    let time = date == nil ? now : date!
    SetSDK.instance.customEventsSketch.add(event: event, date: time)
    SetSDK.instance.eventContextInterpreter.add(event: event)
  }

  public static func stats(event: String) -> EventStats {
    guard let eventData = SetSDK.instance.customEventsSketch.find(byEventName: event),
          let last = eventData.bins.map({$0.center}).max(),
          let first = eventData.bins.map({$0.center}).min() else {
      return EventStats(label: event)
    }
    return EventStats(
      label: event,
      total: eventData.bins.count,
      first: Date(timeIntervalSince1970: TimeInterval(first)),
      last: Date(timeIntervalSince1970: TimeInterval(last))
    )
  }

}
